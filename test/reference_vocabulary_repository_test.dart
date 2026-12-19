import 'package:deutsch_guide/features/vocabulary/data/reference_vocabulary_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'loads and validates the complete reference vocabulary snapshot',
    () async {
      const repository = ReferenceVocabularyRepository();
      final catalogue = await repository.load();

      expect(catalogue.entries, hasLength(2946));
      expect(catalogue.topics, hasLength(80));
      expect(catalogue.countWithArticle, 1894);
      expect(
        catalogue.entries.map((entry) => entry.sourceKey).toSet(),
        hasLength(2946),
      );

      final entriesByLevel = <String, int>{};
      final entriesByArticle = <String, int>{};
      for (final entry in catalogue.entries) {
        entriesByLevel.update(
          entry.topic.sourceLevel,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
        final article = entry.article ?? 'none';
        entriesByArticle.update(
          article,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }

      expect(entriesByLevel, {'A1': 1331, 'A2': 1031, 'B1': 584});
      expect(entriesByArticle, {
        'der': 692,
        'die': 825,
        'das': 377,
        'none': 1052,
      });

      final ohneArtikel = catalogue.entries.firstWhere(
        (entry) => entry.lemma == 'ich',
      );
      expect(ohneArtikel.article, isNull);
      expect(ohneArtikel.displayLemma, 'ich');

      final mitArtikel = catalogue.entries.firstWhere(
        (entry) => entry.lemma == 'Küche',
      );
      expect(mitArtikel.article, 'die');
      expect(mitArtikel.displayLemma, 'die Küche');

      expect(
        catalogue.source['usagePolicy'],
        'reference_only_not_eligible_for_srs_or_curated_a1_catalog',
      );
    },
  );
}
