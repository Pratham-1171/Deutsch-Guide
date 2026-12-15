import 'dart:io';

import 'package:deutsch_guide/core/database/database_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('upgrades a real v1 database to v2 and preserves cached vocabulary',
      () async {
    final tempDirectory =
        await Directory.systemTemp.createTemp('deutsch-guide-migration-');
    final databasePath = path.join(tempDirectory.path, 'v1.db');

    try {
      final v1 = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE vocab_cache (
                word TEXT PRIMARY KEY,
                payload TEXT NOT NULL,
                cached_at TEXT NOT NULL
              )
            ''');
          },
        ),
      );

      await v1.insert('vocab_cache', {
        'word': 'der-tisch',
        'payload': '{"translation":"table"}',
        'cached_at': DateTime.utc(2026, 12, 1).toIso8601String(),
      });
      await v1.close();

      final v2 = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: 2,
          onUpgrade: DatabaseHelper.instance.upgradeDatabase,
        ),
      );

      try {
        final cached = await v2.query('vocab_cache');
        final schedule = await v2.query('vocab_review_schedule');
        final indexes = await v2.rawQuery(
          "PRAGMA index_list('vocab_review_schedule')",
        );

        expect(cached, hasLength(1));
        expect(cached.single['word'], 'der-tisch');
        expect(schedule, isEmpty);
        expect(
          indexes.map((row) => row['name']),
          contains('idx_vocab_review_schedule_due'),
        );
        expect(await v2.getVersion(), 2);
      } finally {
        await v2.close();
      }
    } finally {
      await tempDirectory.delete(recursive: true);
    }
  });
}
