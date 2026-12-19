// Records or checks the Phase 2 protected baseline.
//
//   dart tool/phase2_baseline.dart --write   regenerate the fixture
//   dart tool/phase2_baseline.dart --check   compare the app with the fixture
//
// Regenerate only as a deliberate, reviewed step: the fixture is what stops
// vocabulary, curriculum and NLP data from changing unnoticed.
import 'dart:convert';
import 'dart:io';

const vocabularyPath = 'assets/learning_content/v1/a1_vocabulary.json';
const curriculumPath = 'assets/curriculum/v1/a1.json';
const lexiconPath = 'lib/features/nlp/domain/german_lexicon.dart';
const fixturePath = 'test/fixtures/phase2_baseline.json';

Map<String, Object?> readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;

/// Reads a `'key': 'value',` map literal out of the lexicon source.
Map<String, String> readMap(String source, String name) {
  final start = source.indexOf(RegExp('$name\\s*=\\s*<String, String>\\{'));
  if (start < 0) throw StateError('Map $name not found in $lexiconPath.');
  final end = source.indexOf('};', start);
  final body = source.substring(source.indexOf('{', start) + 1, end);
  return {
    for (final m in RegExp(r"'([^']+)':\s*'([^']+)'").allMatches(body))
      m.group(1)!: m.group(2)!,
  };
}

Map<String, Object?> snapshot() {
  final lexicon = File(lexiconPath).readAsStringSync();
  return {
    'purpose': 'Phase 2 protected baseline. See docs/PHASE_2_BASELINE.md.',
    'vocabulary': readJson(vocabularyPath),
    'curriculum': readJson(curriculumPath),
    'lexicon': {
      'nounGenders': readMap(lexicon, 'nounGenders'),
      'verbForms': readMap(lexicon, '_verbs'),
    },
  };
}

void main(List<String> args) {
  final mode = args.isEmpty ? '' : args.first;
  if (mode == '--write') {
    File(fixturePath).writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(snapshot())}\n',
    );
    stdout.writeln('Wrote $fixturePath');
  } else if (mode == '--check') {
    final expected = readJson(fixturePath);
    final actual = snapshot();
    var ok = true;
    for (final key in ['curriculum', 'lexicon']) {
      if (jsonEncode(expected[key]) != jsonEncode(actual[key])) {
        stderr.writeln('CHANGED: $key');
        ok = false;
      }
    }
    final before = {
      for (final e in (expected['vocabulary']! as Map)['entries'] as List)
        (e as Map)['id']: e,
    };
    final now = {
      for (final e in (actual['vocabulary']! as Map)['entries'] as List)
        (e as Map)['id']: e,
    };
    for (final id in before.keys) {
      if (jsonEncode(before[id]) != jsonEncode(now[id])) {
        stderr.writeln('CHANGED OR MISSING vocabulary record: $id');
        ok = false;
      }
    }
    stdout.writeln(ok ? 'Baseline intact.' : 'Baseline violated.');
    exit(ok ? 0 : 1);
  } else {
    stderr.writeln('Usage: dart tool/phase2_baseline.dart --write | --check');
    exit(64);
  }
}
