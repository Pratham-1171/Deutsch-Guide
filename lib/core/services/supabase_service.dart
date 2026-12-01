import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env_config.dart';

/// Initializes the Supabase client from the selected Flutter dotenv asset.
///
/// Only public anon/publishable credentials belong in these bundled files.
/// Production startup fails closed when configuration is missing or invalid.
class SupabaseService {
  SupabaseService._();

  static Future<void> initialize({
    required String envFileName,
    bool required = false,
  }) async {
    await EnvConfig.load(fileName: envFileName);

    if (!EnvConfig.hasSupabase) {
      if (required) {
        throw StateError(
          'Supabase configuration is missing or invalid in $envFileName.',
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
