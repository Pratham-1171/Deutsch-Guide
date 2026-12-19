import 'package:flutter_test/flutter_test.dart';

import '../../tool/phase2_compare.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reproduces the A1 comparison counts without approving source rows', () {
    final report = buildReport();

    expect(report.rows, hasLength(61));
    expect(report.counts, containsPair('meaning_coverage_match', 56));
    expect(report.counts, containsPair('meaning_disagreement', 3));
    expect(report.counts, containsPair('app_only', 2));
    expect(report.counts.containsKey('article_disagreement'), isFalse);
    expect(report.flagCounts, containsPair('meaning_nuance', 1));
    expect(
      report.flagCounts,
      containsPair('source_has_additional_senses', 2),
    );
    expect(
      report.flagCounts,
      containsPair('topic_differs_from_provisional_map', 4),
    );

    expect(report.candidates, hasLength(654));
    expect(report.issues['same_lemma_and_article_repeated'], hasLength(6));
    expect(report.issues['same_lemma_different_articles'], hasLength(2));
    expect(report.issues['lemma_has_unusual_characters'], hasLength(3));

    expect(report.json, contains('"decisionStatus": "needs_review"'));
    expect(
      report.markdown,
      contains('These are candidates only, not approved noun records.'),
    );
  });
}
