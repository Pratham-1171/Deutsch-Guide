import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../../../core/services/srs_service.dart';
import 'vocabulary_repository.dart';

/// Bridges the reviewed A1 vocabulary catalog into the local SRS queue.
///
/// Enrollment is idempotent: new catalog IDs are cached and scheduled as due
/// immediately, while existing schedule rows are never reset.
class SrsReviewRepository {
  const SrsReviewRepository({
    required VocabularyRepository vocabularyRepository,
    required SrsService srsService,
    Database? database,
  })  : _vocabularyRepository = vocabularyRepository,
        _srsService = srsService,
        _database = database;

  final VocabularyRepository _vocabularyRepository;
  final SrsService _srsService;
  final Database? _database;

  Future<Database> get _db async =>
      _database ?? await DatabaseHelper.instance.database;

  /// Initializes the reviewed A1 catalog and returns all due review cards.
  ///
  /// Existing content is refreshed from the authoritative catalog, but the
  /// schedule is inserted only for IDs that have not already been enrolled.
  /// A single transaction keeps the cache and schedule in step.
  Future<List<VocabularyEntry>> loadDueCards({DateTime? now}) async {
    if (!_srsService.isEnabled) return const [];

    final catalog = await _vocabularyRepository.loadLevel('A1');
    final initializedAt = (now ?? DateTime.now()).toUtc();
    final db = await _db;

    await db.transaction((txn) async {
      for (final entry in catalog.entries) {
        await txn.insert(
          'vocab_cache',
          {
            'word': entry.id,
            'payload': jsonEncode(_serialize(entry)),
            'cached_at': initializedAt.toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        await txn.insert(
          'vocab_review_schedule',
          {
            'word_id': entry.id,
            'next_review_date': initializedAt.toIso8601String(),
            'ease_factor': 2.5,
            'leitner_box': 1,
            'interval_days': 1,
            'review_count': 0,
            'last_reviewed_at': null,
            'last_quality': null,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });

    final dueRows = await _srsService.getDueVocabulary(now: initializedAt);
    return dueRows
        .map(_deserializeDueRow)
        .toList(growable: false);
  }

  Map<String, Object?> _serialize(VocabularyEntry entry) => {
        'id': entry.id,
        'lemma': entry.lemma,
        'article': entry.article.name,
        'plural': entry.plural,
        'meaningEn': entry.meaningEn,
        'topicId': entry.topicId,
        'exampleDe': entry.exampleDe,
        'exampleEn': entry.exampleEn,
        'level': entry.level,
      };

  VocabularyEntry _deserializeDueRow(Map<String, Object?> row) {
    final wordId = row['word_id'];
    final payload = row['payload'];
    if (wordId is! String || payload is! String) {
      throw const FormatException(
        'A due vocabulary record is missing its ID or cached content.',
      );
    }

    final decoded = jsonDecode(payload);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'A due vocabulary payload must be a JSON object.',
      );
    }

    final entry = VocabularyEntry.fromJson(decoded);
    if (entry.id != wordId) {
      throw FormatException(
        'Vocabulary payload ID does not match schedule ID: $wordId.',
      );
    }
    return entry;
  }
}

final srsServiceProvider = Provider<SrsService>((ref) => SrsService());

final srsReviewRepositoryProvider = Provider<SrsReviewRepository>((ref) {
  return SrsReviewRepository(
    vocabularyRepository: ref.watch(vocabularyRepositoryProvider),
    srsService: ref.watch(srsServiceProvider),
  );
});
