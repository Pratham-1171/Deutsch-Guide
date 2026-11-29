import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

/// Owns the app's local SQLite database.
///
/// The database is intentionally local-only at this stage. Schema migrations
/// and feature-specific repositories will be added in later sync iterations.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'deutsch_guide.db';
  static const int _databaseVersion = 1;

  Database? _database;

  /// Returns the lazily opened database, reusing the same connection.
  Future<Database> get database async {
    final existingDatabase = _database;
    if (existingDatabase != null) return existingDatabase;

    final openedDatabase = await _initDatabase();
    _database = openedDatabase;
    return openedDatabase;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final databasePath = path.join(databasesPath, _databaseName);

    return openDatabase(
      databasePath,
      version: _databaseVersion,
      onCreate: (db, version) => createTables(db),
    );
  }

  /// Creates the initial cache schema. Future versions should use migrations.
  Future<void> createTables(Database db) async {
    await db.execute('''
      CREATE TABLE vocab_cache (
        word TEXT PRIMARY KEY,
        payload TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');
  }
}
