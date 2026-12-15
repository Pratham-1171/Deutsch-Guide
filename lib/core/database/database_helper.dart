import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

/// Owns the app's local SQLite database.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'deutsch_guide.db';
  static const int _databaseVersion = 2;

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
      onUpgrade: upgradeDatabase,
    );
  }

  /// Applies ordered schema upgrades to an existing local database.
  ///
  /// Kept as a named callback so migration tests can exercise the same
  /// upgrade path used by [openDatabase].
  Future<void> upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2 && newVersion >= 2) {
      await createVocabReviewScheduleTable(db);
    }
  }

  /// Creates all tables for a fresh install.
  Future<void> createTables(Database db) async {
    await db.execute('''
      CREATE TABLE vocab_cache (
        word TEXT PRIMARY KEY,
        payload TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');
    await createVocabReviewScheduleTable(db);
  }

  /// Adds the local SRS schedule. Dates are stored as UTC ISO-8601 strings.
  Future<void> createVocabReviewScheduleTable(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE vocab_review_schedule (
        word_id TEXT PRIMARY KEY,
        next_review_date TEXT NOT NULL,
        ease_factor REAL NOT NULL DEFAULT 2.5
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_vocab_review_schedule_due
      ON vocab_review_schedule (next_review_date)
    ''');
  }
}
