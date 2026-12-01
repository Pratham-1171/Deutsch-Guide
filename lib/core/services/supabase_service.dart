import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env_config.dart';

/// Initializes Supabase after the selected entry point loads flutter_dotenv.
///
/// Only public anon/publishable credentials belong in dotenv assets.
/// Production startup fails closed when configuration is missing or invalid.
class SupabaseService {
  SupabaseService._();

  static Future<void> initialize({bool required = false}) async {
    if (!EnvConfig.hasSupabase) {
      if (required) {
        throw StateError(
          'Supabase configuration is missing or invalid for production.',
        );
      }
      return;
    }

    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabaseAnonKey,
    );
  }
}
