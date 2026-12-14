import 'package:deutsch_guide/core/database/database_helper.dart';
import 'package:deutsch_guide/core/services/srs_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database database;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    database = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await database.execute('''
      CREATE TABLE vocab_cache (
        word TEXT PRIMARY KEY,
        payload TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE vocab_review_schedule (
        word_id TEXT PRIMARY KEY,
        next_review_date TEXT NOT NULL,
        ease_factor REAL NOT NULL DEFAULT 2.5
      )
    ''');
  });

  tearDown(() async {
    await database.close();
  });

  test('returns due items at the date boundary with cached vocabulary', () async {
    final now = DateTime.utc(2026, 12, 1, 9);
    final before = now.subtract(const Duration(minutes: 1)).toIso8601String();
    final after = now.add(const Duration(days: 1)).toIso8601String();

    await database.insert('vocab_cache', {
      'word': 'der-tisch',
      'payload': '{"translation":"table"}',
      'cached_at': now.toIso8601String(),
    });
    await database.insert('vocab_review_schedule', {
      'word_id': 'der-tisch',
      'next_review_date': before,
      'ease_factor': 2.5,
    });
    await database.insert('vocab_review_schedule', {
      'word_id': 'das-buch',
      'next_review_date': now.toIso8601String(),
      'ease_factor': 2.3,
    });
    await database.insert('vocab_review_schedule', {
      'word_id': 'die-blume',
      'next_review_date': after,
      'ease_factor': 2.5,
    });

    final service = SrsService(database: database, enabled: true);
    final due = await service.getDueVocabulary(now: now);

    expect(
      due.map((row) => row['word_id']).toList(),
      ['der-tisch', 'das-buch'],
    );
    expect(due.first['payload'], '{"translation":"table"}');
  });

  test('disabled SRS returns no vocabulary', () async {
    await database.insert('vocab_review_schedule', {
      'word_id': 'der-tisch',
      'next_review_date': DateTime.utc(2026).toIso8601String(),
      'ease_factor': 2.5,
    });

    final service = SrsService(database: database, enabled: false);
    final due = await service.getDueVocabulary(now: DateTime.utc(2027));

    expect(due, isEmpty);
  });

  test('adding the review table preserves existing cached vocabulary', () async {
    await database.insert('vocab_cache', {
      'word': 'der-tisch',
      'payload': '{"translation":"table"}',
      'cached_at': DateTime.utc(2026).toIso8601String(),
    });

    // Simulate a v1 database, which has vocab_cache but no review table.
    await database.execute('DROP TABLE vocab_review_schedule');
    await DatabaseHelper.instance.createVocabReviewScheduleTable(database);

    final cached = await database.query('vocab_cache');
    final schedule = await database.query('vocab_review_schedule');

    expect(cached, hasLength(1));
    expect(cached.single['word'], 'der-tisch');
    expect(schedule, isEmpty);
  });
}
