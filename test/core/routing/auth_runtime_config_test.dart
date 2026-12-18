import 'package:deutsch_guide/app.dart';
import 'package:deutsch_guide/core/services/supabase_client_provider.dart';
import 'package:deutsch_guide/features/auth/providers/auth_providers.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
      final client = SupabaseClient(
        'https://auth-runtime-config.supabase.co',
        'test-publishable-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(client.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [supabaseClientProvider.overrideWithValue(client)],
          child: const GermanLearningApp(),
        ),
      );
      await tester.pumpAndSettle();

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
