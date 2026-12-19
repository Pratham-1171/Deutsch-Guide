import 'package:deutsch_guide/core/config/feature_flags.dart';
import 'package:deutsch_guide/features/profile/domain/learner_profile.dart';
import 'package:deutsch_guide/features/profile/presentation/learner_dashboard_screen.dart';
import 'package:deutsch_guide/features/profile/providers/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Runs in both builds: CI repeats it with --dart-define=FF_SRS=true.
void main() {
  testWidgets('signed-in dashboard entry follows the feature gate', (
    tester,
  ) async {
    const profile = LearnerProfile(
      id: 'test-learner',
      displayName: 'Test Learner',
      currentLevel: 'A1',
      createdAt: null,
      updatedAt: null,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnerProfileProvider.overrideWith((ref) async => profile),
        ],
        child: const MaterialApp(home: LearnerDashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hallo, Test Learner!'), findsOneWidget);
    expect(find.text('Vocabulary'), findsOneWidget);
    expect(
      find.text('Vocabulary review'),
      FeatureFlags.showSrsReview ? findsOneWidget : findsNothing,
    );
  });
}
