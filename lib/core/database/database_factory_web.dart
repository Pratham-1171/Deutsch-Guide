import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Stores the database in IndexedDB. Needs web/sqlite3.wasm and
/// web/sqflite_sw.js, created by `dart run sqflite_common_ffi_web:setup`.
Future<void> configureDatabaseFactory() async {
  databaseFactory = databaseFactoryFfiWeb;
}
