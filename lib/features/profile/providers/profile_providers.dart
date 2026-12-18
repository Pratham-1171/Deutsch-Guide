import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env_config.dart';
import '../../../core/services/supabase_client_provider.dart';
import '../data/profile_repository.dart';
import '../domain/learner_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository?>((ref) {
  if (!EnvConfig.hasSupabase) return null;
  return ProfileRepository(ref.watch(supabaseClientProvider));
});

/// Emits auth changes so profile data is reloaded after sign-in or sign-out.
final profileAuthChangesProvider = StreamProvider<AuthState>((ref) {
  if (!EnvConfig.hasSupabase) return const Stream<AuthState>.empty();
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange;
});

final learnerProfileProvider = FutureProvider<LearnerProfile?>((ref) async {
  ref.watch(profileAuthChangesProvider);
  final repository = ref.watch(profileRepositoryProvider);
  return repository?.loadCurrentProfile();
});
