import 'package:deutsch_guide/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(finder, findsWidgets);
  }

  testWidgets('dashboard dictionary link opens the reference dictionary', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: GermanLearningApp()));
    await pumpUntil(tester, find.text('Dictionary'));

    await tester.tap(find.text('Dictionary'));
    await pumpUntil(
      tester,
      find.byKey(const ValueKey('reference-vocabulary-search')),
    );

    expect(find.text('German Dictionary'), findsOneWidget);
    expect(find.text('2946 matching entries'), findsOneWidget);
  });
}
