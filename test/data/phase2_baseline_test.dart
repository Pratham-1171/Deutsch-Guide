import 'dart:convert';
import 'dart:io';

import 'package:deutsch_guide/features/nlp/domain/german_lexicon.dart';
import 'package:deutsch_guide/features/nlp/domain/german_nlp_models.dart';
import 'package:flutter_test/flutter_test.dart';

// Phase 2 may add reviewed vocabulary, but it must not change what learners
// already have. If a test here fails, that change needs an owner-approved
// migration; only then regenerate the fixture with
// `dart tool/phase2_baseline.dart --write`.
Map<String, Object?> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

void main() {
  final baseline = _json('test/fixtures/phase2_baseline.json');
  final baselineVocabulary = baseline['vocabulary']! as Map<String, Object?>;
  final baselineEntries = (baselineVocabulary['entries']! as List)
      .cast<Map<String, Object?>>();
  final currentVocabulary = _json(
    'assets/learning_content/v1/a1_vocabulary.json',
  );
  final currentEntries = (currentVocabulary['entries']! as List)
      .cast<Map<String, Object?>>();

  group('A1 vocabulary catalog', () {
    test('keeps every baseline record and ID unchanged', () {
      final current = {for (final e in currentEntries) e['id']: e};
      for (final entry in baselineEntries) {
        expect(
          current[entry['id']],
          equals(entry),
          reason: 'Record ${entry['id']} was changed or removed.',
        );
      }
    });

    test('never lowers the content or schema version', () {
      expect(
        currentVocabulary['contentVersion']! as int,
        greaterThanOrEqualTo(baselineVocabulary['contentVersion']! as int),
      );
      expect(
        currentVocabulary['schemaVersion'],
        baselineVocabulary['schemaVersion'],
      );
    });

    test('keeps unique IDs and lemmas, and stays A1-only', () {
      final ids = currentEntries.map((e) => e['id']).toList();
      final lemmas = currentEntries.map((e) => e['lemma']).toList();
      expect(ids.toSet(), hasLength(ids.length));
      expect(lemmas.toSet(), hasLength(lemmas.length));
      for (final entry in currentEntries) {
        expect(entry['level'], 'A1', reason: '${entry['id']}');
      }
    });

    test('keeps every field SRS review reads', () {
      for (final entry in currentEntries) {
        for (final field in [
          'id',
          'lemma',
          'article',
          'meaningEn',
          'exampleDe',
          'exampleEn',
        ]) {
          expect(
            (entry[field] as String?)?.trim(),
            isNotEmpty,
            reason: '${entry['id']} is missing $field',
          );
        }
      }
    });
  });

  test('A1 curriculum lessons, prompts and answer keys are unchanged', () {
    expect(
      _json('assets/curriculum/v1/a1.json'),
      equals(baseline['curriculum']),
    );
  });

  group('NLP lexicon', () {
    final lexicon = baseline['lexicon']! as Map<String, Object?>;
    const engine = GermanLexicon();

    test('keeps every baseline noun gender', () {
      final nouns = (lexicon['nounGenders']! as Map).cast<String, String>();
      for (final noun in nouns.entries) {
        expect(
          GermanLexicon.nounGenders[noun.key],
          noun.value,
          reason: noun.key,
        );
        expect(
          engine.partOfSpeechFor(noun.key),
          GermanPartOfSpeech.noun,
          reason: noun.key,
        );
      }
    });

    test('keeps every baseline verb form and its lemma', () {
      final verbs = (lexicon['verbForms']! as Map).cast<String, String>();
      for (final verb in verbs.entries) {
        expect(engine.lemmaFor(verb.key), verb.value, reason: verb.key);
        expect(
          engine.partOfSpeechFor(verb.key),
          GermanPartOfSpeech.verb,
          reason: verb.key,
        );
      }
    });

    test('leaves unknown words unknown', () {
      expect(engine.partOfSpeechFor('Qwertzuiop'), GermanPartOfSpeech.unknown);
    });
  });
}
