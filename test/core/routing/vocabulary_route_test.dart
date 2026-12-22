import 'package:deutsch_guide/app.dart';
import 'package:deutsch_guide/core/routing/app_router.dart';
import 'package:deutsch_guide/core/routing/app_routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('Vocabulary is a real route with a word detail child', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: GermanLearningApp()));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(GermanLearningApp)),
    );
    final routes = container
        .read(routerProvider)
        .configuration
        .routes
        .whereType<GoRoute>();
    final vocabulary = routes.singleWhere(
      (route) => route.name == AppRoutes.vocabulary.name,
    );

    expect(vocabulary.path, AppRoutes.vocabulary.path);
    expect(vocabulary.routes.whereType<GoRoute>().map((r) => r.name), [
      AppRoutes.vocabularyWord.name,
    ]);
  });
}
