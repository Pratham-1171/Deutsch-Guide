import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Windows needs the FFI backend. Android, iOS and macOS keep the sqflite
/// plugin's own factory.
Future<void> configureDatabaseFactory() async {
  if (!Platform.isWindows) return;

  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  // The FFI default is relative to the working directory, which is not stable
  // for an installed desktop app.
  final appData = Platform.environment['LOCALAPPDATA'];
  if (appData == null || appData.isEmpty) {
    throw StateError('LOCALAPPDATA is not available for the Windows database.');
  }
  await databaseFactory.setDatabasesPath(
    path.join(appData, 'deutsch_guide'),
  );
}
