import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env_config.dart';
import '../../../core/services/supabase_client_provider.dart';
import '../data/auth_repository.dart';

/// Null when the app is running in its intentional no-backend demo mode.
final authRepositoryProvider = Provider<AuthRepository?>((ref) {
  if (!EnvConfig.hasSupabase) return null;
  return AuthRepository(ref.watch(supabaseClientProvider));
});
