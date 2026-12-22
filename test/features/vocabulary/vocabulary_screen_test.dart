import 'package:deutsch_guide/core/routing/app_routes.dart';
import 'package:deutsch_guide/features/vocabulary/data/vocabulary_repository.dart';
import 'package:deutsch_guide/features/vocabulary/presentation/vocabulary_screen.dart';
import 'package:deutsch_guide/features/vocabulary/presentation/vocabulary_word_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// In-memory repository: no asset or database work inside the widget test.
class _FakeRepository implements VocabularyRepository {
  _FakeRepository(this.load);

  Future<VocabularyCatalog> Function() load;

  @override
  Future<VocabularyCatalog> loadLevel(String level) => load();
}

// Test fixtures only; these are not curriculum content.
VocabularyEntry _entry(
  String lemma,
  GermanArticle article,
  String meaning,
  String topic, {
  String? plural,
}) => VocabularyEntry(
  id: 'noun.${lemma.toLowerCase()}',
  lemma: lemma,
  article: article,
  plural: plural,
  meaningEn: meaning,
  topicId: topic,
  exampleDe: 'Das ist $lemma.',
  exampleEn: 'That is $meaning.',
  level: 'A1',
);

final _catalog = VocabularyCatalog(
  contentVersion: 1,
  schemaVersion: 1,
  level: 'A1',
  entries: [
    _entry('Tisch', GermanArticle.der, 'table', 'home', plural: 'Tische'),
    _entry('Küche', GermanArticle.die, 'kitchen', 'home', plural: 'Küchen'),
    _entry('Wasser', GermanArticle.das, 'water', 'food_drink'),
    _entry('Mutter', GermanArticle.die, 'mother', 'family_people'),
  ],
);

Widget _app(_FakeRepository repository, {String location = '/vocabulary'}) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        name: AppRoutes.vocabulary.name,
        path: AppRoutes.vocabulary.path,
        builder: (context, state) => const VocabularyScreen(),
        routes: [
          GoRoute(
            name: AppRoutes.vocabularyWord.name,
            path: ':wordId',
            builder: (context, state) =>
                VocabularyWordScreen(wordId: state.pathParameters['wordId']!),
          ),
        ],
      ),
      GoRoute(
        name: AppRoutes.dictionary.name,
        path: AppRoutes.dictionary.path,
        builder: (context, state) => const Text('Dictionary page'),
      ),
    ],
  );
  return ProviderScope(
    overrides: [vocabularyRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  Future<void> open(WidgetTester tester, [_FakeRepository? repository]) async {
    await tester.pumpWidget(
      _app(repository ?? _FakeRepository(() async => _catalog)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists the reviewed words with article and meaning', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('A1 vocabulary · 4 words'), findsOneWidget);
    expect(find.text('4 words'), findsOneWidget);
    expect(find.text('die Küche'), findsOneWidget);
    expect(find.text('der Tisch'), findsOneWidget);
    expect(find.text('kitchen'), findsOneWidget);
  });

  testWidgets('search narrows the list and clears again', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField), 'kitchen');
    await tester.pump();
    expect(find.text('die Küche'), findsOneWidget);
    expect(find.text('der Tisch'), findsNothing);
    expect(find.text('1 word'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('der Tisch'), findsOneWidget);
    expect(find.text('4 words'), findsOneWidget);
  });

  testWidgets('finds umlaut words typed without the umlaut', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField), 'kuche');
    await tester.pump();

    expect(find.text('die Küche'), findsOneWidget);
    expect(find.text('der Tisch'), findsNothing);
  });

  testWidgets('topic chips filter the list', (tester) async {
    await open(tester);

    await tester.tap(find.text('Food & drink (1)'));
    await tester.pump();

    expect(find.text('das Wasser'), findsOneWidget);
    expect(find.text('der Tisch'), findsNothing);

    await tester.tap(find.text('All (4)'));
    await tester.pump();
    expect(find.text('der Tisch'), findsOneWidget);
  });

  testWidgets('says so when nothing matches', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();

    expect(find.text('No words match your search.'), findsOneWidget);
  });

  testWidgets('opens a word and shows article, plural, meaning, example', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('der Tisch'));
    await tester.pumpAndSettle();

    expect(find.text('der Tisch'), findsOneWidget);
    expect(find.text('Tische'), findsOneWidget);
    expect(find.text('table'), findsOneWidget);
    expect(find.text('Das ist Tisch.'), findsOneWidget);
    expect(find.text('That is table.'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('states a missing plural instead of inventing one', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('das Wasser'));
    await tester.pumpAndSettle();

    expect(find.text('No plural form recorded.'), findsOneWidget);
  });

  testWidgets('an unknown word ID shows a clear message', (tester) async {
    await tester.pumpWidget(
      _app(
        _FakeRepository(() async => _catalog),
        location: '/vocabulary/noun.unknown',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('This word is not in the A1 vocabulary.'), findsOneWidget);
  });

  testWidgets('recovers from a load error', (tester) async {
    final repository = _FakeRepository(() async => throw StateError('load'));
    await open(tester, repository);

    expect(find.text('The vocabulary could not be loaded.'), findsOneWidget);

    repository.load = () async => _catalog;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('der Tisch'), findsOneWidget);
  });

  testWidgets('points to the separate Dictionary for any other word', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();

    expect(find.text('Dictionary page'), findsOneWidget);
  });
}
