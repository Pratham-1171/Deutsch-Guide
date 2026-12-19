import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:deutsch_guide/core/config/env_config.dart';

void main() {
  setUp(() {
    dotenv.clean();
  });

  test('reads Supabase URL and anon key from dotenv', () {
    dotenv.loadFromString(
      envString: '''
SUPABASE_URL=https://learner-test.supabase.co
SUPABASE_ANON_KEY=public-anon-key
''',
    );

    expect(EnvConfig.supabaseUrl, 'https://learner-test.supabase.co');
    expect(EnvConfig.supabaseAnonKey, 'public-anon-key');
    expect(EnvConfig.hasSupabase, isTrue);
  });

  test('supports the publishable-key variable name', () {
    dotenv.loadFromString(
      envString: '''
SUPABASE_URL=https://learner-test.supabase.co
SUPABASE_PUBLISHABLE_KEY=public-publishable-key
''',
    );

    expect(EnvConfig.supabaseAnonKey, 'public-publishable-key');
    expect(EnvConfig.hasSupabase, isTrue);
  });

  test('rejects an invalid URL or missing key', () {
    dotenv.loadFromString(
      envString: '''
SUPABASE_URL=not-a-url
SUPABASE_ANON_KEY=public-anon-key
''',
    );

    expect(EnvConfig.hasSupabase, isFalse);
  });

  test('keeps Supabase disabled when no dotenv values are loaded', () {
    expect(EnvConfig.supabaseUrl, isEmpty);
    expect(EnvConfig.supabaseAnonKey, isEmpty);
    expect(EnvConfig.hasSupabase, isFalse);
  });
}
