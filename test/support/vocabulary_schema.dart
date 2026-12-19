// Phase 2 vocabulary schema rules, kept as plain Dart so they are easy to test.
// The rules are specified in docs/VOCABULARY_SCHEMA_V2.md. This is test-side
// tooling only; production code is unchanged.
import 'dart:convert';
import 'dart:io';

const v1Fields = {
  'id',
  'lemma',
  'partOfSpeech',
  'level',
  'article',
  'plural',
  'meaningEn',
  'topicId',
  'exampleDe',
  'exampleEn',
};
const v2OptionalFields = {'senseGloss'};
const v2RequiredFields = {...v1Fields, 'numberBehavior'};
const articles = {'der', 'die', 'das'};
const cefrLevels = {'A1', 'A2', 'B1', 'B2', 'C1', 'C2'};
const numberBehaviors = {'countable', 'singular_only', 'plural_only'};
const decisions = {'approved', 'rejected', 'deferred', 'needs_review'};
const sourceLevels = {'A1', 'A2', 'B1', 'unlabeled'};
const levelEvidence = {
  'source_label',
  'curriculum_use',
  'frequency_list',
  'editorial_judgement',
};

/// The one existing ID that is not derived from its German lemma.
const legacyIdExceptions = {'noun.family'};

final _slugPart = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');
final _combining = RegExp('[\u0300-\u036f]');
final _topicId = RegExp(r'^[a-z]+(_[a-z]+)*$');
final _sha256 = RegExp(r'^[0-9a-f]{64}$');

/// Conservative ID slug: lowercase, umlauts and ß spelled out, spaces and
/// hyphens become `-`. Returns null if the lemma needs a manual decision.
String? slugForLemma(String lemma) {
  final out = StringBuffer();
  for (final rune in lemma.trim().toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    switch (ch) {
      case 'ä':
        out.write('ae');
      case 'ö':
        out.write('oe');
      case 'ü':
        out.write('ue');
      case 'ß':
        out.write('ss');
      case ' ' || '-':
        out.write('-');
      default:
        if (!RegExp('[a-z0-9]').hasMatch(ch)) return null;
        out.write(ch);
    }
  }
  final slug = out.toString().replaceAll(RegExp('-+'), '-');
  return _slugPart.hasMatch(slug) ? slug : null;
}

/// Validates one learner-facing noun record. [version] 1 is the frozen
/// production contract; 2 adds `numberBehavior` and optional `senseGloss`.
List<String> validateNounRecord(
  Map<String, Object?> r, {
  required int version,
}) {
  final errors = <String>[];
  final required = version == 1 ? v1Fields : v2RequiredFields;
  final allowed = version == 1
      ? v1Fields
      : {...v2RequiredFields, ...v2OptionalFields};
  for (final key in required) {
    if (!r.containsKey(key)) errors.add('missing_$key');
  }
  for (final key in r.keys) {
    if (!allowed.contains(key)) errors.add('unknown_field_$key');
  }

  String? text(String key) {
    final value = r[key];
    return value is String ? value : null;
  }

  for (final key in [
    'id',
    'lemma',
    'meaningEn',
    'topicId',
    'exampleDe',
    'exampleEn',
  ]) {
    if (r.containsKey(key) && (text(key)?.trim().isEmpty ?? true)) {
      errors.add('empty_$key');
    }
  }
  if (r['partOfSpeech'] != 'noun' && r.containsKey('partOfSpeech')) {
    errors.add('unsupported_partOfSpeech');
  }
  if (r.containsKey('level') && !cefrLevels.contains(r['level'])) {
    errors.add('invalid_level');
  }
  if (r.containsKey('article') && !articles.contains(r['article'])) {
    errors.add('invalid_article');
  }

  final lemma = text('lemma');
  if (lemma != null && lemma.trim().isNotEmpty) {
    if (lemma != lemma.trim()) errors.add('lemma_untrimmed');
    if (_combining.hasMatch(lemma)) errors.add('lemma_not_composed');
    if (RegExp(r'^(der|die|das)\s', caseSensitive: false).hasMatch(lemma)) {
      errors.add('lemma_has_article');
    }
    if (lemma.trim().isNotEmpty &&
        lemma.trim()[0] == lemma.trim()[0].toLowerCase() &&
        lemma.trim()[0] != lemma.trim()[0].toUpperCase()) {
      errors.add('lemma_not_capitalized');
    }
  }

  final topic = text('topicId');
  if (topic != null && topic.trim().isNotEmpty && !_topicId.hasMatch(topic)) {
    errors.add('invalid_topicId');
  }

  final id = text('id');
  if (id != null && id.trim().isNotEmpty) {
    final parts = id.split('.');
    if (parts.length < 2 ||
        parts.length > 3 ||
        parts.first != 'noun' ||
        !parts.skip(1).every(_slugPart.hasMatch)) {
      errors.add('invalid_id_format');
    } else if (lemma != null &&
        !legacyIdExceptions.contains(id) &&
        parts[1] != slugForLemma(lemma)) {
      errors.add('id_not_from_lemma');
    }
    if (parts.length == 3 && version == 1) errors.add('sense_suffix_needs_v2');
    if (parts.length == 3 && version == 2 && text('senseGloss') == null) {
      errors.add('sense_suffix_without_gloss');
    }
  }

  if (r.containsKey('plural')) {
    final plural = r['plural'];
    if (plural != null && (plural is! String || plural.trim().isEmpty)) {
      errors.add('invalid_plural');
    }
    if (version == 2) {
      final behavior = r['numberBehavior'];
      if (r.containsKey('numberBehavior') &&
          !numberBehaviors.contains(behavior)) {
        errors.add('invalid_numberBehavior');
      }
      if (behavior == 'countable' && plural == null) {
        errors.add('countable_without_plural');
      }
      if (behavior == 'singular_only' && plural != null) {
        errors.add('singular_only_with_plural');
      }
      if (behavior == 'plural_only' &&
          (plural == null || article(r) != 'die')) {
        errors.add('plural_only_needs_plural_and_die');
      }
    }
  }
  if (r.containsKey('senseGloss') &&
      (text('senseGloss')?.trim().isEmpty ?? true)) {
    errors.add('empty_senseGloss');
  }
  return errors..sort();
}

String? article(Map<String, Object?> r) => r['article'] as String?;

/// Catalog-level rules: unique IDs, one level, no hidden homonyms or collisions.
List<String> validateCatalog(
  List<Map<String, Object?>> records, {
  required String level,
}) {
  final errors = <String>[];
  final ids = <String>{};
  final lemmaGroups = <String, List<Map<String, Object?>>>{};
  final slugOwners = <String, String>{};
  for (final r in records) {
    final id = r['id'] as String;
    if (!ids.add(id)) errors.add('duplicate_id:$id');
    if (r['level'] != level) errors.add('mixed_level:$id');
    final lemma = r['lemma'] as String;
    lemmaGroups.putIfAbsent(lemma.toLowerCase(), () => []).add(r);
    final slug = slugForLemma(lemma);
    if (slug != null) {
      final owner = slugOwners[slug];
      if (owner != null && owner != lemma) errors.add('slug_collision:$slug');
      slugOwners[slug] = lemma;
    }
  }
  for (final group in lemmaGroups.values) {
    if (group.length < 2) continue;
    final bare = group.where((r) => (r['id'] as String).split('.').length == 2);
    final lemma = group.first['lemma'];
    if (bare.length != 1) errors.add('sense_group_needs_one_primary:$lemma');
    final glosses = group.map((r) => r['senseGloss']).toList();
    if (glosses.where((g) => g != null).toSet().length !=
        glosses.where((g) => g != null).length) {
      errors.add('duplicate_senseGloss:$lemma');
    }
    final meanings = group.map((r) => r['meaningEn']).toSet();
    if (meanings.length != group.length) {
      errors.add('senses_not_distinct:$lemma');
    }
  }
  return errors..sort();
}

/// Validates one source-manifest row (provenance, kept out of the app asset).
List<String> validateProvenanceRow(Map<String, Object?> row) {
  final errors = <String>[];
  for (final key in ['recordId', 'decision', 'reviewedLevel', 'sources']) {
    if (!row.containsKey(key)) errors.add('missing_$key');
  }
  if (row.containsKey('decision') && !decisions.contains(row['decision'])) {
    errors.add('invalid_decision');
  }
  if (row.containsKey('reviewedLevel') &&
      row['reviewedLevel'] != null &&
      !cefrLevels.contains(row['reviewedLevel'])) {
    errors.add('invalid_reviewedLevel');
  }
  final sources = row['sources'];
  if (sources is! List || sources.isEmpty) {
    errors.add('sources_empty');
  } else {
    for (final s in sources) {
      if (s is! Map) {
        errors.add('invalid_source');
        continue;
      }
      for (final key in ['archive', 'path', 'key']) {
        if (s[key] is! String || (s[key] as String).trim().isEmpty) {
          errors.add('source_missing_$key');
        }
      }
      final path = s['path'];
      if (path is String &&
          (path.startsWith('/') ||
              path.contains('..') ||
              path.contains(r'\'))) {
        errors.add('source_path_not_relative');
      }
      if (!sourceLevels.contains(s['sourceLevel'])) {
        errors.add('invalid_sourceLevel');
      }
      if (s['sha256'] is! String || !_sha256.hasMatch(s['sha256'] as String)) {
        errors.add('invalid_sha256');
      }
    }
  }
  if (row['decision'] == 'approved') {
    for (final key in ['reviewer', 'reviewedAt']) {
      if (row[key] is! String || (row[key] as String).trim().isEmpty) {
        errors.add('approved_missing_$key');
      }
    }
    final evidence = row['levelEvidence'];
    if (evidence is! List ||
        evidence.isEmpty ||
        !evidence.every(levelEvidence.contains)) {
      errors.add('approved_needs_levelEvidence');
    }
    if (row['reviewedLevel'] == null) {
      errors.add('approved_missing_reviewedLevel');
    }
  }
  return errors..sort();
}

Object? readFixture(String name) => jsonDecode(
  File('test/fixtures/vocabulary_schema/$name').readAsStringSync(),
);

/// Runs every fixture file and returns human-readable failures (empty = pass).
List<String> checkFixtures() {
  final failures = <String>[];
  void expectErrors(String label, List<String> actual, List<String> expected) {
    final want = [...expected]..sort();
    if (actual.join(',') != want.join(',')) {
      failures.add(
        '$label: expected [${want.join(', ')}] got [${actual.join(', ')}]',
      );
    }
  }

  for (final c
      in (readFixture('records.json')! as List).cast<Map<String, Object?>>()) {
    expectErrors(
      c['name']! as String,
      validateNounRecord(
        (c['record']! as Map).cast<String, Object?>(),
        version: c['version']! as int,
      ),
      (c['errors']! as List).cast<String>(),
    );
  }
  for (final c
      in (readFixture('catalogs.json')! as List).cast<Map<String, Object?>>()) {
    expectErrors(
      c['name']! as String,
      validateCatalog(
        (c['records']! as List).cast<Map<String, Object?>>(),
        level: c['level']! as String,
      ),
      (c['errors']! as List).cast<String>(),
    );
  }
  for (final c
      in (readFixture('provenance.json')! as List)
          .cast<Map<String, Object?>>()) {
    expectErrors(
      c['name']! as String,
      validateProvenanceRow((c['row']! as Map).cast<String, Object?>()),
      (c['errors']! as List).cast<String>(),
    );
  }
  for (final c
      in (readFixture('id_slugs.json')! as List).cast<Map<String, Object?>>()) {
    final slug = slugForLemma(c['lemma']! as String);
    if (slug != c['slug']) {
      failures.add('slug ${c['lemma']}: expected ${c['slug']} got $slug');
    }
  }
  return failures;
}
