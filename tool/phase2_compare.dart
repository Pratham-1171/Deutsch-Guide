// Reproducible comparison of the source reference bundle with the curated
// A1 catalogue. It creates review evidence only and never changes app data.
//
//   dart tool/phase2_compare.dart --write
//   dart tool/phase2_compare.dart --check
import 'dart:convert';
import 'dart:io';

import 'phase2_compare_lib.dart';

const sourcePrefix =
    'assets/learning_content/v1/reference_vocabulary_v1.segment';
const appCatalogPath = 'assets/learning_content/v1/a1_vocabulary.json';
const reportMarkdownPath = 'docs/phase2/COMPARISON_A1_NOUNS.md';
const reportJsonPath = 'docs/phase2/COMPARISON_A1_NOUNS.json';

Map<String, Object?> readJson(String path) =>
    (jsonDecode(File(path).readAsStringSync()) as Map).cast<String, Object?>();

Map<String, Object?> sourceJson(SourceRecord record) => {
  'key': record.n,
  'article': record.article,
  'de': record.de,
  'en': record.en,
  'topic': record.topic,
  'level': record.level,
};

Map<String, Object?> loadSnapshot() {
  final parts = <String>[];
  for (var i = 0; i <= 10; i++) {
    final segment = i.toString().padLeft(2, '0');
    parts.add(File('$sourcePrefix$segment.b64').readAsStringSync().trim());
  }
  final bytes = gzip.decode(base64.decode(parts.join()));
  final decoded = jsonDecode(utf8.decode(bytes));
  if (decoded is! Map) {
    throw const FormatException('Reference vocabulary root must be an object.');
  }
  final snapshot = decoded.cast<String, Object?>();
  if (snapshot['schemaVersion'] != 1 || snapshot['referenceOnly'] != true) {
    throw const FormatException('Unsupported reference vocabulary schema.');
  }
  return snapshot;
}

List<SourceRecord> loadSourceRecords(Map<String, Object?> snapshot) {
  final topicsValue = snapshot['topics'];
  final entriesValue = snapshot['entries'];
  if (topicsValue is! List || entriesValue is! List) {
    throw const FormatException(
      'Reference vocabulary topics or entries missing.',
    );
  }

  final topics = <({String name, String level})>[];
  for (final value in topicsValue) {
    if (value is! List ||
        value.length != 2 ||
        value[0] is! String ||
        value[1] is! String) {
      throw const FormatException('Invalid reference vocabulary topic.');
    }
    topics.add((name: value[0] as String, level: value[1] as String));
  }

  final keys = <int>{};
  final records = <SourceRecord>[];
  for (final value in entriesValue) {
    if (value is! List ||
        value.length != 5 ||
        value[0] is! int ||
        (value[1] != null && value[1] is! String) ||
        value[2] is! String ||
        value[3] is! String ||
        value[4] is! int) {
      throw const FormatException('Invalid reference vocabulary record.');
    }
    final topicIndex = value[4] as int;
    if (topicIndex < 0 || topicIndex >= topics.length) {
      throw const FormatException('Source record references an unknown topic.');
    }
    final key = value[0] as int;
    if (!keys.add(key)) {
      throw FormatException('Duplicate source vocabulary key: $key.');
    }
    final article = value[1] as String?;
    if (article != null && !{'der', 'die', 'das'}.contains(article)) {
      throw FormatException('Unsupported source article: $article.');
    }
    records.add(
      SourceRecord(
        n: key,
        article: article,
        de: value[2] as String,
        en: value[3] as String,
        topic: topics[topicIndex].name,
        level: topics[topicIndex].level,
      ),
    );
  }
  return records;
}

List<AppRecord> loadAppRecords() {
  final values = readJson(appCatalogPath)['entries'];
  if (values is! List) {
    throw const FormatException('Curated A1 vocabulary entries missing.');
  }
  return values
      .map((value) {
        if (value is! Map) {
          throw const FormatException('Invalid curated A1 vocabulary entry.');
        }
        final row = value.cast<String, Object?>();
        return AppRecord(
          id: row['id'] as String,
          lemma: row['lemma'] as String,
          article: row['article'] as String,
          meaningEn: row['meaningEn'] as String,
          topicId: row['topicId'] as String,
          level: row['level'] as String,
        );
      })
      .toList(growable: false);
}

class ComparisonReport {
  const ComparisonReport({
    required this.json,
    required this.markdown,
    required this.counts,
    required this.flagCounts,
    required this.rows,
    required this.candidates,
    required this.issues,
  });

  final String json;
  final String markdown;
  final Map<String, int> counts;
  final Map<String, int> flagCounts;
  final List<AppComparison> rows;
  final List<SourceRecord> candidates;
  final Map<String, List<SourceRecord>> issues;
}

ComparisonReport buildReport() {
  final snapshot = loadSnapshot();
  final source = loadSourceRecords(snapshot);
  final app = loadAppRecords();

  final rows = [for (final record in app) compareAppRecord(record, source)];
  final candidates = sourceOnlyCandidates(source, app, level: 'A1');
  final issues = sourceInternalIssues(source);

  final counts = <String, int>{};
  final flagCounts = <String, int>{};
  for (final row in rows) {
    counts.update(row.classification, (count) => count + 1, ifAbsent: () => 1);
    for (final flag in row.flags) {
      flagCounts.update(flag, (count) => count + 1, ifAbsent: () => 1);
    }
  }

  final candidatesByTopic = <String, int>{};
  for (final candidate in candidates) {
    candidatesByTopic.update(
      candidate.topic,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
  }

  final sourceInfo = (snapshot['source']! as Map).cast<String, Object?>();
  final json = const JsonEncoder.withIndent('  ').convert({
    'source': sourceInfo,
    'sourceRecordCount': source.length,
    'appRecordCount': app.length,
    'classificationCounts': counts,
    'flagCounts': flagCounts,
    'appRecords': [
      for (final row in rows)
        {
          'id': row.app.id,
          'lemma': row.app.lemma,
          'article': row.app.article,
          'classification': row.classification,
          'flags': row.flags,
          'sourceRecords': row.sources.map(sourceJson).toList(),
          'decisionStatus': 'needs_review',
        },
    ],
    'sourceOnlyA1ArticleBearingCandidates': [
      for (final candidate in candidates)
        {...sourceJson(candidate), 'decisionStatus': 'needs_review'},
    ],
    'sourceInternalIssues': {
      for (final entry in issues.entries)
        entry.key: entry.value.map(sourceJson).toList(),
    },
  });

  final md = StringBuffer()
    ..writeln('# Phase 2 — A1 source vocabulary comparison')
    ..writeln()
    ..writeln(
      '**Status:** First-pass evidence only. Every source candidate is '
      '`needs_review`; nothing here is approved or imported.',
    )
    ..writeln()
    ..writeln('## Source')
    ..writeln()
    ..writeln('| Item | Value |')
    ..writeln('|---|---|')
    ..writeln('| Bundle | `${sourceInfo['file']}` |')
    ..writeln('| Bundle SHA-256 | `${sourceInfo['sha256']}` |')
    ..writeln('| Module | `${sourceInfo['module']}` |')
    ..writeln('| Parsed records | ${source.length} |')
    ..writeln('| Topics | ${(snapshot['topics']! as List).length} |')
    ..writeln('| Curated A1 records | ${app.length} |')
    ..writeln()
    ..writeln(
      'The source provides article markers but no part-of-speech field, '
      'plural forms or example sentences. Article-bearing rows are not '
      'certified nouns. A1/A2/B1 are source labels, not reviewed CEFR decisions.',
    )
    ..writeln()
    ..writeln('## App record comparison')
    ..writeln()
    ..writeln('| Classification | Records |')
    ..writeln('|---|---:|');
  for (final entry in counts.entries) {
    md.writeln('| `${entry.key}` | ${entry.value} |');
  }
  md
    ..writeln()
    ..writeln('| Review flag | Records |')
    ..writeln('|---|---:|');
  if (flagCounts.isEmpty) md.writeln('| none | 0 |');
  for (final entry in flagCounts.entries) {
    md.writeln('| `${entry.key}` | ${entry.value} |');
  }
  md
    ..writeln()
    ..writeln('### App records needing attention')
    ..writeln()
    ..writeln(
      '| App ID | Lemma | Class | Flags | Source (key · article · gloss · '
      'level · topic) |',
    )
    ..writeln('|---|---|---|---|---|');
  for (final row in rows.where(
    (row) => row.classification != classMeaningCovered || row.flags.isNotEmpty,
  )) {
    final matches = row.sources.isEmpty
        ? '—'
        : row.sources
              .map(
                (record) =>
                    '${record.n} · ${record.article ?? '—'} · ${record.en} · '
                    '${record.level} · ${record.topic}',
              )
              .join('<br>');
    md.writeln(
      '| `${row.app.id}` | ${row.app.lemma} | '
      '`${row.classification}` | '
      '${row.flags.isEmpty ? '—' : row.flags.join(', ')} | $matches |',
    );
  }

  md
    ..writeln()
    ..writeln('## Source-only A1 article-bearing candidates')
    ..writeln()
    ..writeln(
      '${candidates.length} source rows labelled A1 have an article and no '
      'matching app lemma/article pair. These are candidates only, not '
      'approved noun records. Full rows and source keys are in the JSON.',
    )
    ..writeln()
    ..writeln('| Source topic | Rows |')
    ..writeln('|---|---:|');
  final topicRows = candidatesByTopic.entries.toList()
    ..sort(
      (a, b) => b.value != a.value
          ? b.value.compareTo(a.value)
          : a.key.compareTo(b.key),
    );
  for (final entry in topicRows) {
    md.writeln('| ${entry.key} | ${entry.value} |');
  }

  md
    ..writeln()
    ..writeln('## Source-internal quality flags')
    ..writeln()
    ..writeln('| Issue | Rows |')
    ..writeln('|---|---:|');
  for (final entry in issues.entries) {
    md.writeln('| `${entry.key}` | ${entry.value.length} |');
  }
  md
    ..writeln()
    ..writeln(
      'Repeated rows, article splits and unusual lemma formatting are flags '
      'only. Possible homonyms are preserved; no records are merged.',
    );

  return ComparisonReport(
    json: '$json\n',
    markdown: md.toString(),
    counts: counts,
    flagCounts: flagCounts,
    rows: rows,
    candidates: candidates,
    issues: issues,
  );
}

void main(List<String> args) {
  final mode = args.isEmpty ? '' : args.first;
  if (mode != '--write' && mode != '--check') {
    stderr.writeln('Usage: dart tool/phase2_compare.dart --write | --check');
    exit(64);
  }

  final report = buildReport();
  final markdownFile = File(reportMarkdownPath);
  final jsonFile = File(reportJsonPath);
  if (mode == '--write') {
    markdownFile.parent.createSync(recursive: true);
    markdownFile.writeAsStringSync(report.markdown);
    jsonFile.writeAsStringSync(report.json);
    stdout.writeln('Wrote $reportMarkdownPath and $reportJsonPath');
    return;
  }

  final isCurrent =
      markdownFile.existsSync() &&
      jsonFile.existsSync() &&
      markdownFile.readAsStringSync() == report.markdown &&
      jsonFile.readAsStringSync() == report.json;
  stdout.writeln(
    isCurrent
        ? 'Comparison report is current.'
        : 'Comparison report is stale or missing.',
  );
  exit(isCurrent ? 0 : 1);
}
