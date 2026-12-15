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
    await DatabaseHelper.instance.createVocabReviewScheduleTable(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('returns due items at the date boundary with cached data', () async {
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

  test('disabled SRS does not read or write review data', () async {
    final service = SrsService(database: database, enabled: false);

    expect(
      await service.getDueVocabulary(now: DateTime.utc(2027)),
      isEmpty,
    );
    expect(
      await service.recordReview(
        wordId: 'der-tisch',
        quality: SrsAnswerQuality.good,
        now: DateTime.utc(2026, 12, 1),
      ),
      isNull,
    );
    expect(await database.query('vocab_review_schedule'), isEmpty);
  });

  test('Leitner quality advances, holds and resets the review box', () async {
    final service = SrsService(database: database, enabled: true);
    final firstReview = DateTime.utc(2026, 12, 1, 9);

    final good = await service.recordReview(
      wordId: 'der-tisch',
      quality: SrsAnswerQuality.good,
      now: firstReview,
    );
    expect(good?.leitnerBox, 2);
    expect(good?.intervalDays, 2);
    expect(good?.reviewCount, 1);
    expect(good?.nextReviewDate, firstReview.add(const Duration(days: 2)));

    final hard = await service.recordReview(
      wordId: 'der-tisch',
      quality: SrsAnswerQuality.hard,
      now: firstReview.add(const Duration(days: 2)),
    );
    expect(hard?.leitnerBox, 2);
    expect(hard?.intervalDays, 2);
    expect(hard?.reviewCount, 2);

    final easy = await service.recordReview(
      wordId: 'der-tisch',
      quality: SrsAnswerQuality.easy,
      now: firstReview.add(const Duration(days: 4)),
    );
    expect(easy?.leitnerBox, 4);
    expect(easy?.intervalDays, 7);
    expect(easy?.reviewCount, 3);

    final again = await service.recordReview(
      wordId: 'der-tisch',
      quality: SrsAnswerQuality.again,
      now: firstReview.add(const Duration(days: 11)),
    );
    expect(again?.leitnerBox, 1);
    expect(again?.intervalDays, 1);
    expect(again?.reviewCount, 4);

    final rows = await database.query('vocab_review_schedule');
    expect(rows, hasLength(1));
    expect(rows.single['last_quality'], 'again');
    expect(
      rows.single['last_reviewed_at'],
      firstReview.add(const Duration(days: 11)).toIso8601String(),
    );
  });

  test('answer grader accepts exact variants case-insensitively', () {
    expect(
      SrsAnswerGrader.isCorrect(
        submittedAnswer: '  A   TABLE ',
        acceptedAnswers: ['table', 'a table'],
      ),
      isTrue,
    );
    expect(
      SrsAnswerGrader.isCorrect(
        submittedAnswer: 'Buch',
        acceptedAnswers: ['book'],
      ),
      isFalse,
    );
    expect(
      SrsAnswerGrader.isCorrect(
        submittedAnswer: 'table.',
        acceptedAnswers: ['table'],
      ),
      isFalse,
    );
    expect(
      SrsAnswerGrader.isCorrect(
        submittedAnswer: '   ',
        acceptedAnswers: [''],
      ),
      isFalse,
    );
  });

  test('empty word IDs are rejected before writing', () async {
    final service = SrsService(database: database, enabled: true);

    expect(
      () => service.recordReview(
        wordId: '  ',
        quality: SrsAnswerQuality.good,
      ),
      throwsArgumentError,
    );
    expect(await database.query('vocab_review_schedule'), isEmpty);
  });

  test('adds review table without losing cached vocabulary', () async {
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
