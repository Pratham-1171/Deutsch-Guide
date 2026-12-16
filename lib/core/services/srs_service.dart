import 'package:sqflite/sqflite.dart';

import '../config/feature_flags.dart';
import '../database/database_helper.dart';

/// Learner-reported recall quality for one vocabulary review.
enum SrsAnswerQuality { again, hard, good, easy }

/// Exact-match grading for authored vocabulary answers.
///
/// Matching is case-insensitive and whitespace-normalized. It deliberately
/// does not infer semantic equivalence or silently remove punctuation.
class SrsAnswerGrader {
  const SrsAnswerGrader._();

  static bool isCorrect({
    required String submittedAnswer,
    required Iterable<String> acceptedAnswers,
  }) {
    final submitted = _normalize(submittedAnswer);
    if (submitted.isEmpty) return false;

    return acceptedAnswers.any(
      (answer) => _normalize(answer) == submitted,
    );
  }

  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

/// The persisted result of a vocabulary review.
class SrsReviewSchedule {
  const SrsReviewSchedule({
    required this.wordId,
    required this.leitnerBox,
    required this.intervalDays,
    required this.reviewCount,
    required this.lastReviewedAt,
    required this.nextReviewDate,
    required this.quality,
  });

  final String wordId;
  final int leitnerBox;
  final int intervalDays;
  final int reviewCount;
  final DateTime lastReviewedAt;
  final DateTime nextReviewDate;
  final SrsAnswerQuality quality;
}

/// Local, feature-flagged vocabulary review service.
///
/// Scheduling uses a small five-box Leitner system. Answer correctness and
/// learner-reported recall quality remain separate: callers should record
/// [SrsAnswerQuality.again] after an incorrect answer.
class SrsService {
  SrsService({
    Database? database,
    bool? enabled,
  })  : _database = database,
        _enabled = enabled ?? FeatureFlags.enableSRS;

  static const List<int> _intervalDaysByBox = [1, 2, 4, 7, 14];

  final Database? _database;
  final bool _enabled;

  /// Whether SRS operations are enabled for this service instance.
  bool get isEnabled => _enabled;

  Future<Database> get _db async =>
      _database ?? await DatabaseHelper.instance.database;

  /// Returns due schedule rows (and cached vocabulary payload when present).
  ///
  /// next_review_date values are stored as UTC ISO-8601 strings. An explicit
  /// [now] makes the date boundary deterministic in tests.
  Future<List<Map<String, Object?>>> getDueVocabulary({DateTime? now}) async {
    if (!_enabled) return const [];

    final cutoff = (now ?? DateTime.now()).toUtc().toIso8601String();
    return (await _db).rawQuery(
      '''
      SELECT
        schedule.word_id,
        schedule.next_review_date,
        schedule.ease_factor,
        schedule.leitner_box,
        schedule.interval_days,
        schedule.review_count,
        schedule.last_reviewed_at,
        schedule.last_quality,
        cache.payload
      FROM vocab_review_schedule AS schedule
      LEFT JOIN vocab_cache AS cache
        ON cache.word = schedule.word_id
      WHERE schedule.next_review_date <= ?
      ORDER BY schedule.next_review_date ASC, schedule.word_id ASC
      ''',
      [cutoff],
    );
  }

  /// Records one review and atomically persists its next due date.
  ///
  /// Again resets the learner to box 1; Hard keeps the current box; Good
  /// advances one box; Easy advances two boxes. The interval table is
  /// [1, 2, 4, 7, 14] days. All timestamps are persisted in UTC.
  ///
  /// Returns null without writing when SRS is disabled.
  Future<SrsReviewSchedule?> recordReview({
    required String wordId,
    required SrsAnswerQuality quality,
    DateTime? now,
  }) async {
    if (!_enabled) return null;

    final normalizedWordId = wordId.trim();
    if (normalizedWordId.isEmpty) {
      throw ArgumentError.value(wordId, 'wordId', 'Must not be empty.');
    }

    final reviewedAt = (now ?? DateTime.now()).toUtc();
    final db = await _db;

    return db.transaction((txn) async {
      final existing = await txn.query(
        'vocab_review_schedule',
        columns: ['leitner_box', 'review_count'],
        where: 'word_id = ?',
        whereArgs: [normalizedWordId],
        limit: 1,
      );

      final currentBox = existing.isEmpty
          ? 1
          : (existing.single['leitner_box'] as num).toInt();
      final currentReviewCount = existing.isEmpty
          ? 0
          : (existing.single['review_count'] as num).toInt();

      final proposedBox = switch (quality) {
        SrsAnswerQuality.again => 1,
        SrsAnswerQuality.hard => currentBox,
        SrsAnswerQuality.good => currentBox + 1,
        SrsAnswerQuality.easy => currentBox + 2,
      };
      final nextBox = proposedBox.clamp(1, _intervalDaysByBox.length).toInt();
      final intervalDays = _intervalDaysByBox[nextBox - 1];
      final nextReviewDate = reviewedAt.add(Duration(days: intervalDays));
      final reviewCount = currentReviewCount + 1;

      await txn.insert(
        'vocab_review_schedule',
        {
          'word_id': normalizedWordId,
          'next_review_date': nextReviewDate.toIso8601String(),
          'leitner_box': nextBox,
          'interval_days': intervalDays,
          'review_count': reviewCount,
          'last_reviewed_at': reviewedAt.toIso8601String(),
          'last_quality': quality.name,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      return SrsReviewSchedule(
        wordId: normalizedWordId,
        leitnerBox: nextBox,
        intervalDays: intervalDays,
        reviewCount: reviewCount,
        lastReviewedAt: reviewedAt,
        nextReviewDate: nextReviewDate,
        quality: quality,
      );
    });
  }
}
