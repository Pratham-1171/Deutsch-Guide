import 'package:sqflite/sqflite.dart';

import '../config/feature_flags.dart';
import '../database/database_helper.dart';

/// Reads due vocabulary review entries from the local SQLite store.
///
/// The scheduler is deliberately read-only in this first slice. Review
/// interval updates and answer-quality grading can be added independently.
class SrsService {
  SrsService({
    Database? database,
    bool? enabled,
  })  : _database = database,
        _enabled = enabled ?? FeatureFlags.enableSRS;

  final Database? _database;
  final bool _enabled;

  Future<Database> get _db async =>
      _database ?? await DatabaseHelper.instance.database;

  /// Returns due schedule rows (and cached vocabulary payload when present).
  ///
  /// next_review_date values must be stored as UTC ISO-8601 strings.
  /// An explicit now is available for deterministic tests.
  Future<List<Map<String, Object?>>> getDueVocabulary({DateTime? now}) async {
    if (!_enabled) return const [];

    final cutoff = (now ?? DateTime.now()).toUtc().toIso8601String();
    return (await _db).rawQuery(
      '''
      SELECT
        schedule.word_id,
        schedule.next_review_date,
        schedule.ease_factor,
        cache.payload
      FROM vocab_review_schedule AS schedule
      LEFT JOIN vocab_cache AS cache
        ON cache.word = schedule.word_id
      WHERE schedule.next_review_date <= ?
      ORDER BY schedule.next_review_date ASC
      ''',
      [cutoff],
    );
  }
}
