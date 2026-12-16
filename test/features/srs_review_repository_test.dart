import 'dart:convert';

import 'package:deutsch_guide/core/database/database_helper.dart';
import 'package:deutsch_guide/core/services/srs_service.dart';
import 'package:deutsch_guide/features/vocabulary/data/srs_review_repository.dart';
import 'package:deutsch_guide/features/vocabulary/data/vocabulary_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Database database;
  late SrsService srsService;
  late VocabularyRepository vocabularyRepository;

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

    vocabularyRepository = const VocabularyRepository();
    srsService = SrsService(database: database, enabled: true);
  });

  tearDown(() async {
    await database.close();
  });

  SrsReviewRepository buildRepository({
    SrsService? service,
  }) {
    return SrsReviewRepository(
      vocabularyRepository: vocabularyRepository,
      srsService: service ?? srsService,
      database: database,
    );
  }

  test('enrolls the reviewed A1 catalog and returns complete due cards',
      () async {
    final now = DateTime.utc(2026, 12, 16, 8);
    final catalog = await vocabularyRepository.loadLevel('A1');
    final cards = await buildRepository().loadDueCards(now: now);

    expect(cards, hasLength(catalog.entries.length));
    expect(
      await database.query('vocab_cache'),
      hasLength(catalog.entries.length),
    );
    expect(
      await database.query('vocab_review_schedule'),
      hasLength(catalog.entries.length),
    );

    final family = cards.singleWhere((entry) => entry.id == 'noun.family');
    expect(family.lemma, 'Familie');
    expect(family.article, GermanArticle.die);
    expect(family.meaningEn, 'family');
    expect(family.exampleDe, 'Das ist meine Familie.');
    expect(family.exampleEn, 'This is my family.');

    final stored = await database.query(
      'vocab_cache',
      where: 'word = ?',
      whereArgs: ['noun.family'],
      limit: 1,
    );
    final payload = jsonDecode(stored.single['payload']! as String);
    expect(payload['id'], 'noun.family');
    expect(payload['article'], 'die');
    expect(payload['meaningEn'], 'family');
  });

  test('repeated enrollment does not reset a reviewed schedule', () async {
    final now = DateTime.utc(2026, 12, 16, 8);
    final repository = buildRepository();

    await repository.loadDueCards(now: now);
    await srsService.recordReview(
      wordId: 'noun.family',
      quality: SrsAnswerQuality.good,
      now: now,
    );

    final before = (await database.query(
      'vocab_review_schedule',
      where: 'word_id = ?',
      whereArgs: ['noun.family'],
      limit: 1,
    )).single;

    final cards = await repository.loadDueCards(
      now: now.add(const Duration(days: 1)),
    );
    final after = (await database.query(
      'vocab_review_schedule',
      where: 'word_id = ?',
      whereArgs: ['noun.family'],
      limit: 1,
    )).single;

    expect(after['leitner_box'], before['leitner_box']);
    expect(after['interval_days'], before['interval_days']);
    expect(after['review_count'], before['review_count']);
    expect(after['next_review_date'], before['next_review_date']);
    expect(
      cards.any((entry) => entry.id == 'noun.family'),
      isFalse,
    );
  });

  test('disabled SRS does not load or enroll vocabulary', () async {
    final disabled = SrsService(database: database, enabled: false);
    final cards = await buildRepository(service: disabled).loadDueCards(
      now: DateTime.utc(2026, 12, 16),
    );

    expect(cards, isEmpty);
    expect(await database.query('vocab_cache'), isEmpty);
    expect(await database.query('vocab_review_schedule'), isEmpty);
  });

  test('malformed due payload fails safely instead of inventing content',
      () async {
    final now = DateTime.utc(2026, 12, 16, 8);
    await database.insert('vocab_cache', {
      'word': 'legacy.invalid',
      'payload': '{not-json',
      'cached_at': now.toIso8601String(),
    });
    await database.insert('vocab_review_schedule', {
      'word_id': 'legacy.invalid',
      'next_review_date': now.subtract(const Duration(minutes: 1))
          .toIso8601String(),
    });

    await expectLater(
      buildRepository().loadDueCards(now: now),
      throwsFormatException,
    );
  });

  test('catalog enrollment rolls back if schedule storage is unavailable',
      () async {
    final brokenDatabase =
        await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await brokenDatabase.execute('''
      CREATE TABLE vocab_cache (
        word TEXT PRIMARY KEY,
        payload TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');
    final repository = SrsReviewRepository(
      vocabularyRepository: vocabularyRepository,
      srsService: SrsService(database: brokenDatabase, enabled: true),
      database: brokenDatabase,
    );

    await expectLater(
      repository.loadDueCards(now: DateTime.utc(2026, 12, 16)),
      throwsA(isA<DatabaseException>()),
    );
    expect(await brokenDatabase.query('vocab_cache'), isEmpty);
    await brokenDatabase.close();
  });
}
