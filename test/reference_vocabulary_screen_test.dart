import 'package:deutsch_guide/features/vocabulary/presentation/reference_vocabulary_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpUntil(
    WidgetTester tester,
    Finder finder,
  ) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(finder, findsWidgets);
  }

  testWidgets('searches reference entries and preserves missing articles', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ReferenceVocabularyScreen()),
      ),
    );
    await pumpUntil(tester, find.text('2946 matching entries'));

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
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ReferenceVocabularyScreen()),
      ),
    );
    await pumpUntil(tester, find.text('2946 matching entries'));

    await tester.tap(
      find.byKey(const ValueKey('reference-vocabulary-level')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('B1').last);
    await tester.pumpAndSettle();

    expect(find.text('584 matching entries'), findsOneWidget);
  });
}
