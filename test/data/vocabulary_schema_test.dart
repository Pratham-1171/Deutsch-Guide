import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/vocabulary_schema.dart';

// Proves the Phase 2 schema and ID rules in docs/VOCABULARY_SCHEMA_V2.md.
void main() {
  final catalog = jsonDecode(
    File('assets/learning_content/v1/a1_vocabulary.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final records = (catalog['entries']! as List).cast<Map<String, Object?>>();

  group('production A1 catalog', () {
    test('every record satisfies the frozen v1 contract and ID policy', () {
      for (final record in records) {
        expect(
          validateNounRecord(record, version: 1),
          isEmpty,
          reason: '${record['id']}',
        );
      }
    });

    test('catalog has no duplicates, collisions or hidden homonyms', () {
      expect(validateCatalog(records, level: 'A1'), isEmpty);
    });

    test('only the documented legacy ID is not derived from its lemma', () {
      final exceptions = records
          .where(
            (r) => r['id'] != 'noun.${slugForLemma(r['lemma']! as String)}',
          )
          .map((r) => r['id'])
          .toSet();
      expect(exceptions, legacyIdExceptions);
    });
  });

  test('fixtures: records, catalogs, provenance rows and ID slugs', () {
    expect(checkFixtures(), isEmpty);
  });
}
