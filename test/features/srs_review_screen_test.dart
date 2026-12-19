import 'package:deutsch_guide/core/database/database_helper.dart';
import 'package:deutsch_guide/core/services/srs_service.dart';
import 'package:deutsch_guide/features/vocabulary/data/srs_review_repository.dart';
import 'package:deutsch_guide/features/vocabulary/data/vocabulary_repository.dart';
import 'package:deutsch_guide/features/vocabulary/presentation/srs_review_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Database database;
  late SrsService service;
  late SrsReviewRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  setUp(() async {
    database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
    );
    await database.execute('''
      CREATE TABLE vocab_cache (
        word TEXT PRIMARY KEY,
        payload TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');
    await DatabaseHelper.instance.createVocabReviewScheduleTable(database);
    service = SrsService(database: database, enabled: true);
    repository = SrsReviewRepository(
      vocabularyRepository: const VocabularyRepository(),
      srsService: service,
      database: database,
    );
  });

  tearDown(() async {
    await database.close();
  });

  Widget buildApp(SrsService reviewService) {
    return ProviderScope(
      overrides: [
        srsServiceProvider.overrideWithValue(reviewService),
        srsReviewRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(home: SrsReviewScreen()),
    );
  }

  // Asset and database work needs real time, which testWidgets fakes. Let it
  // run, then rebuild, for a bounded time so a failure cannot hang CI.
  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(finder, findsWidgets);
  }

  testWidgets('shows A1 noun, checks answer and saves quality', (tester) async {
    final cards = (await tester.runAsync(repository.loadDueCards))!;
    final first = cards.first;

    await tester.pumpWidget(buildApp(service));
    await pumpUntil(tester, find.byType(TextField));

    expect(find.text('${first.article.name} ${first.lemma}'), findsOneWidget);
    await tester.enterText(find.byType(TextField), first.meaningEn);
    await tester.pump();
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();

    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text(first.exampleDe), findsOneWidget);
    expect(find.text('Again'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);

    await tester.ensureVisible(find.text('Good'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Good'));
    await pumpUntil(tester, find.textContaining('1 of '));

    final rows = (await tester.runAsync(
      () => database.query(
        'vocab_review_schedule',
        where: 'word_id = ?',
        whereArgs: [first.id],
        limit: 1,
      ),
    ))!;
    expect(rows.single['review_count'], 1);
    expect(rows.single['last_quality'], 'good');
    expect(find.text('${first.article.name} ${first.lemma}'), findsNothing);
  });

  testWidgets('shows disabled state when SRS is off', (tester) async {
    final disabled = SrsService(database: database, enabled: false);
    await tester.pumpWidget(buildApp(disabled));
    await tester.pumpAndSettle();

    expect(find.text('Vocabulary review is turned off'), findsOneWidget);
    expect(find.text('Check answer'), findsNothing);
  });
}
