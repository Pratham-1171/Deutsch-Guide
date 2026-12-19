import 'package:deutsch_guide/app.dart';
import 'package:deutsch_guide/core/services/supabase_client_provider.dart';
import 'package:deutsch_guide/features/auth/providers/auth_providers.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// A signed-out client with no network, timers or storage, so routing is tested
// without real I/O inside the widget test's fake clock.
class _SignedOutAuth extends Fake implements GoTrueClient {
  @override
  Session? get currentSession => null;

  @override
  Stream<AuthState> get onAuthStateChange => const Stream.empty();
}

class _SignedOutClient extends Fake implements SupabaseClient {
  @override
  final GoTrueClient auth = _SignedOutAuth();
}

void main() {
  setUp(() {
    dotenv.loadFromString(
      envString: '''
SUPABASE_URL=https://auth-runtime-config.supabase.co
SUPABASE_ANON_KEY=test-publishable-key
''',
    );
  });

  testWidgets(
    'dotenv-configured build opens sign-in instead of the demo dashboard',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(_SignedOutClient()),
          ],
          child: const GermanLearningApp(),
        ),
      );
      // Bounded pumps: the async router redirect needs a few frames, and an
      // unbounded settle could hide a hang.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Sign in'), findsOneWidget);
      expect(
        find.text(
          'Account access is not configured in this build. Please install the correctly configured app build.',
        ),
        findsNothing,
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(GermanLearningApp)),
      );
      expect(container.read(authRepositoryProvider), isNotNull);
    },
  );
}
