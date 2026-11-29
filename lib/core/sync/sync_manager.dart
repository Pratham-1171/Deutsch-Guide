import 'package:connectivity_plus/connectivity_plus.dart';

/// Connectivity-gated entry point for future offline-to-online synchronisation.
///
/// This skeleton deliberately does not upload learner data yet. Actual sync
/// must be implemented with authenticated Supabase requests and RLS.
class SyncManager {
  SyncManager({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  /// Returns without attempting work when the device is offline.
  Future<void> syncData() async {
    final results = await _connectivity.checkConnectivity();
    if (results.contains(ConnectivityResult.none)) return;

    // TODO: Process queued local changes using the authenticated Supabase
    // session. Never bypass RLS or send service-role credentials from Flutter.
  }
}
