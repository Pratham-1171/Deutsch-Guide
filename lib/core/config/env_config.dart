import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app_config.dart';

/// Loads public client configuration from the bundled [config.env] asset.
///
/// Create the local asset by copying the root `.env.example` file to
/// `config.env`. The generated file is ignored by Git. Flutter assets are
/// extractable from the application, so this must contain only public values
/// such as a Supabase URL and anon/publishable key—never a service-role key.
class EnvConfig {
  EnvConfig._();

  static Future<void>? _loadFuture;

  /// Loads configuration once. An absent or empty file preserves demo mode.
  static Future<void> load({String fileName = 'config.env'}) {
    return _loadFuture ??= dotenv.load(
      fileName: fileName,
      isOptional: true,
    );
  }

  static String _env(String key) {
    if (!dotenv.isInitialized) return '';
    return (dotenv.env[key] ?? '').trim();
  }

  static String _firstNonEmpty(Iterable<String> values) {
    for (final value in values) {
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  /// Supabase project URL from dotenv, with legacy dart-define fallback.
  static String get supabaseUrl =>
      _firstNonEmpty([_env('SUPABASE_URL'), AppConfig.supabaseUrl]);

  /// Accepts the requested anon-key name and the newer publishable-key name.
  static String get supabaseAnonKey => _firstNonEmpty([
        _env('SUPABASE_ANON_KEY'),
        _env('SUPABASE_PUBLISHABLE_KEY'),
        AppConfig.supabasePublishableKey,
      ]);

  /// True only when both values form a usable HTTP(S) client configuration.
  static bool get hasSupabase {
    final uri = Uri.tryParse(supabaseUrl);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        supabaseAnonKey.isNotEmpty;
  }
}
