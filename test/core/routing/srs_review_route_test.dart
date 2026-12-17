import 'package:deutsch_guide/app.dart';
import 'package:deutsch_guide/core/config/feature_flags.dart';
import 'package:deutsch_guide/core/routing/app_router.dart';
import 'package:deutsch_guide/core/routing/app_routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

// Runs in both builds: CI repeats it with --dart-define=FF_SRS=true.
void main() {
  testWidgets('review route and entry follow the feature gate', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: GermanLearningApp()));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(GermanLearningApp)),
    );
    final hasRoute = container
        .read(routerProvider)
        .configuration
        .routes
        .whereType<GoRoute>()
        .any((route) => route.path == AppRoutes.review.path);

    expect(hasRoute, FeatureFlags.showSrsReview);
    expect(
      find.text('Vocabulary review'),
      FeatureFlags.showSrsReview ? findsOneWidget : findsNothing,
    );
    expect(find.text('Vocabulary'), findsOneWidget);
    expect(find.text('Level A1'), findsOneWidget);
  });
}
