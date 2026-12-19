import 'package:deutsch_guide/features/vocabulary/data/reference_vocabulary_repository.dart';
import 'package:deutsch_guide/features/vocabulary/presentation/reference_vocabulary_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _topicA1 = ReferenceVocabularyTopic(
  name: 'Food & Drink',
  sourceLevel: 'A1',
);
const _topicB1 = ReferenceVocabularyTopic(
  name: 'Work & Professions',
  sourceLevel: 'B1',
);

const _screenTestCatalogue = ReferenceVocabularyCatalog(
  source: <String, Object?>{'referenceOnly': true},
  topics: [_topicA1, _topicB1],
  entries: [
    ReferenceVocabularyEntry(
      sourceKey: 1,
      article: null,
      lemma: 'ich',
      meaningEn: 'I',
      topic: _topicA1,
    ),
    ReferenceVocabularyEntry(
      sourceKey: 2,
      article: 'die',
      lemma: 'Küche',
      meaningEn: 'kitchen',
      topic: _topicA1,
    ),
    ReferenceVocabularyEntry(
      sourceKey: 3,
      article: 'die',
      lemma: 'Erdbeere',
      meaningEn: 'strawberry',
      topic: _topicA1,
    ),
    ReferenceVocabularyEntry(
      sourceKey: 4,
      article: 'der',
      lemma: 'Lehrer',
      meaningEn: 'teacher',
      topic: _topicB1,
    ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpDictionary(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          referenceVocabularyCatalogProvider.overrideWith(
            (ref) async => _screenTestCatalogue,
          ),
        ],
        child: const MaterialApp(home: ReferenceVocabularyScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('searches reference entries and preserves missing articles', (
    tester,
  ) async {
    await pumpDictionary(tester);

    expect(find.text('4 matching entries'), findsOneWidget);
    expect(find.text('ich'), findsOneWidget);
    expect(
      find.textContaining('not used by vocabulary review or SRS'),
      findsOneWidget,
    );

    final search = find.byKey(
      const ValueKey('reference-vocabulary-search'),
    );
    await tester.enterText(search, 'Küche');
    await tester.pump();
    expect(find.text('die Küche'), findsOneWidget);

    await tester.enterText(search, 'Erdbeere');
    await tester.pump();

    expect(find.text('die Erdbeere'), findsOneWidget);
    expect(find.text('die Küche'), findsNothing);
    expect(find.text('1 matching entry'), findsOneWidget);
  });

  testWidgets('source level filter narrows the dictionary', (tester) async {
    await pumpDictionary(tester);

    expect(find.text('4 matching entries'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('reference-vocabulary-level')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1').last);
    await tester.pumpAndSettle();

    expect(find.text('1 matching entry'), findsOneWidget);
    expect(find.text('der Lehrer'), findsOneWidget);
    expect(find.text('die Küche'), findsNothing);
  });
}
