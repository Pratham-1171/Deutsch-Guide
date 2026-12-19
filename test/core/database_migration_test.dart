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

  test(
    'upgrades a real v1 database to v2 and preserves cached vocabulary',
    () async {
      final tempDirectory = await Directory.systemTemp.createTemp(
        'deutsch-guide-migration-v1-',
      );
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
    },
  );

  test(
    'upgrades v2 review rows to v3 Leitner state without data loss',
    () async {
      final tempDirectory = await Directory.systemTemp.createTemp(
        'deutsch-guide-migration-v2-',
      );
      final databasePath = path.join(tempDirectory.path, 'v2.db');

      try {
        final v2 = await databaseFactoryFfi.openDatabase(
          databasePath,
          options: OpenDatabaseOptions(
            version: 2,
            onCreate: (db, version) async {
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
            },
          ),
        );
        await v2.insert('vocab_review_schedule', {
          'word_id': 'der-tisch',
          'next_review_date': DateTime.utc(2026, 12, 3).toIso8601String(),
          'ease_factor': 2.3,
        });
        await v2.close();

        final v3 = await databaseFactoryFfi.openDatabase(
          databasePath,
          options: OpenDatabaseOptions(
            version: 3,
            onUpgrade: DatabaseHelper.instance.upgradeDatabase,
          ),
        );

        try {
          final rows = await v3.query('vocab_review_schedule');
          expect(rows, hasLength(1));
          expect(rows.single['word_id'], 'der-tisch');
          expect(rows.single['ease_factor'], 2.3);
          expect(rows.single['leitner_box'], 1);
          expect(rows.single['interval_days'], 1);
          expect(rows.single['review_count'], 0);
          expect(rows.single['last_reviewed_at'], isNull);
          expect(rows.single['last_quality'], isNull);
          expect(await v3.getVersion(), 3);
        } finally {
          await v3.close();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    },
  );
}
