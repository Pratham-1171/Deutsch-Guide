import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app_config.dart';

/// Loads public client configuration from the bundled [config.env] asset.
///
/// Create the local asset by copying the root `.env.example` file to
/// `config.env`, then replace its placeholders with real public client values.
/// Flutter assets are extractable from the application, so never place a
/// service-role key or other privileged secret in this file.
class EnvConfig {
  EnvConfig._();

  static Future<void>? _loadFuture;

  /// Loads configuration once. An absent or empty file preserves demo mode.
  static Future<void> load({String fileName = 'config.env'}) {
    return _loadFuture ??= dotenv.load(fileName: fileName, isOptional: true);
  }

  static String _env(String key) {
    if (!dotenv.isInitialized) return '';
    return (dotenv.env[key] ?? '').trim();
  }

  static bool _isPlaceholder(String value) {
    final words = value.toLowerCase().split(RegExp(r'[^a-z0-9]+'));
    const placeholders = {
      'your',
      'placeholder',
      'example',
      'replace',
      'changeme',
      'sample',
    };
    return words.any(placeholders.contains);
  }

  static String _firstConfigured(Iterable<String> values) {
    for (final value in values) {
      final candidate = value.trim();
      if (candidate.isNotEmpty && !_isPlaceholder(candidate)) {
        return candidate;
      }
    }
    return '';
  }

  /// Valid build-time values take precedence over dotenv values.
  static String get supabaseUrl =>
      _firstConfigured([AppConfig.supabaseUrl, _env('SUPABASE_URL')]);

  /// Accepts the anon-key name and the newer publishable-key name.
  static String get supabaseAnonKey => _firstConfigured([
    AppConfig.supabasePublishableKey,
    _env('SUPABASE_PUBLISHABLE_KEY'),
    _env('SUPABASE_ANON_KEY'),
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
