import 'package:deutsch_guide/core/config/env_config.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starter template placeholders do not enable Supabase', () {
    dotenv.loadFromString(
      envString: '''
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
''',
    );

    expect(EnvConfig.hasSupabase, isFalse);
  });

  test('valid-looking dotenv values enable Supabase configuration', () {
    dotenv.loadFromString(
      envString: '''
SUPABASE_URL=https://auth-runtime-config.supabase.co
SUPABASE_ANON_KEY=sb_publishable_test_key
''',
    );

    expect(EnvConfig.hasSupabase, isTrue);
    expect(EnvConfig.supabaseUrl, 'https://auth-runtime-config.supabase.co');
    expect(EnvConfig.supabaseAnonKey, 'sb_publishable_test_key');
  });
}
