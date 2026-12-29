// Content checks for the Home & Household slice-1 review (Phase 2, Chunk 3).
// Plain Dart so the same checks run in `flutter test` and on the command line.
import 'dart:convert';
import 'dart:io';

import 'vocabulary_schema.dart';

const sliceRecordsPath =
    'docs/phase2/slice1_home_household_proposed_records.json';
const sliceManifestPath = 'docs/phase2/slice1_home_household_manifest.json';
const baselinePath = 'test/fixtures/phase2_baseline.json';
const sourceModuleSha256 =
    '9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a';

Map<String, Object?> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

List<Map<String, Object?>> _maps(Object? value) =>
    (value! as List).cast<Map<String, Object?>>();

/// Returns failures grouped by check name; every list empty means pass.
Map<String, List<String>> checkHomeHouseholdSlice() {
  final records = _maps(_json(sliceRecordsPath)['records']);
  final rows = _maps(_json(sliceManifestPath)['rows']);
  final baseline = _maps(
    (_json(baselinePath)['vocabulary']! as Map)['entries'],
  );
  final results = <String, List<String>>{};
  List<String> bucket(String name) => results.putIfAbsent(name, () => []);

  final ids = records.map((r) => r['id']! as String).toList();
  final rowsById = {for (final r in rows) r['recordId']! as String: r};

  // Size and scope.
  if (records.isEmpty || records.length > 10) {
    bucket('scope').add('slice has ${records.length} records; expected 1-10');
  }
  for (final r in records) {
    if (r['topicId'] != 'home') bucket('scope').add('${r['id']}: topic');
    if (r['level'] != 'A1') bucket('scope').add('${r['id']}: level');
  }

  // Each record satisfies the frozen v1 contract and ID policy.
  for (final r in records) {
    for (final e in validateNounRecord(r, version: 1)) {
      bucket('v1_contract').add('${r['id']}: $e');
    }
  }

  // Additive only: nothing collides with the 61 protected records.
  final baselineIds = baseline.map((e) => e['id']).toSet();
  final baselineLemmas = baseline.map((e) => e['lemma']).toSet();
  for (final r in records) {
    if (baselineIds.contains(r['id'])) {
      bucket('additive').add('${r['id']} already exists');
    }
    if (baselineLemmas.contains(r['lemma'])) {
      bucket('additive').add('${r['lemma']} already exists');
    }
  }
  for (final e in validateCatalog([...baseline, ...records], level: 'A1')) {
    bucket('combined_catalog').add(e);
  }

  // Provenance: one approved, valid row per record, no orphans.
  for (final id in ids) {
    final row = rowsById[id];
    if (row == null) {
      bucket('provenance').add('$id has no manifest row');
      continue;
    }
    if (row['decision'] != 'approved') {
      bucket('provenance').add('$id is not approved');
    }
  }
  for (final row in rows) {
    for (final e in validateProvenanceRow(row)) {
      bucket('manifest_schema').add('${row['recordId']}: $e');
    }
    final approved = row['decision'] == 'approved';
    if (approved && !ids.contains(row['recordId'])) {
      bucket('provenance').add('${row['recordId']} approved but not proposed');
    }
    if (!approved && ids.contains(row['recordId'])) {
      bucket('provenance').add('${row['recordId']} proposed but not approved');
    }
  }
  if (rowsById.length != rows.length) {
    bucket('provenance').add('duplicate manifest rows');
  }

  // Source traceability matches each record.
  for (final r in records) {
    final id = r['id']! as String;
    final row = rowsById[id];
    if (row == null) continue;
    final source = _maps(row['sources']).first;
    if (source['sourceArticle'] != r['article']) {
      bucket('source_match').add('${r['id']}: article differs from source');
    }
    if (source['sourceLemma'] != r['lemma']) {
      bucket('source_match').add('${r['id']}: lemma differs from source');
    }
    if (source['sha256'] != sourceModuleSha256) {
      bucket('source_match').add('${r['id']}: source hash');
    }
  }

  // Editorial content rules (schema decisions 1, 5 and the selection rules).
  for (final r in records) {
    final lemma = r['lemma']! as String;
    final plural = r['plural'];
    if (plural == null) {
      bucket('editorial')
          .add('${r['id']}: null plural needs a mass-noun review');
    } else if (plural == lemma && !lemma.endsWith('zimmer')) {
      bucket('editorial').add('${r['id']}: zero plural needs written evidence');
    }
    if (!(r['exampleDe']! as String).contains(lemma)) {
      bucket('editorial').add('${r['id']}: example does not use the word');
    }
    if (!(r['exampleDe']! as String).trim().endsWith('.')) {
      bucket('editorial').add('${r['id']}: example is not a sentence');
    }
    final id = r['id']! as String;
    final row = rowsById[id];
    final note = (row?['note'] as String?) ?? '';
    if (!note.contains('Goethe')) {
      bucket('editorial').add('${r['id']}: note lacks a recorded reference');
    }
    final evidence = (row?['levelEvidence'] as List?) ?? const [];
    if (!evidence.contains('curriculum_use')) {
      bucket('editorial').add('${r['id']}: no curriculum level evidence');
    }
  }

  // Deferred words stay deferred and keep their reason.
  for (final row in rows.where((r) => r['decision'] == 'deferred')) {
    if (((row['note'] as String?) ?? '').trim().isEmpty) {
      bucket('deferred').add('${row['recordId']}: no reason recorded');
    }
  }
  return results;
}
