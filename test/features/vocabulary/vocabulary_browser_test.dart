import 'package:deutsch_guide/features/vocabulary/data/vocabulary_repository.dart';
import 'package:deutsch_guide/features/vocabulary/domain/vocabulary_browser.dart';
import 'package:flutter_test/flutter_test.dart';

// Test fixtures only; these are not curriculum content.
VocabularyEntry _entry(
  String lemma,
  GermanArticle article,
  String meaning, {
  String? plural,
  String topic = 'home',
}) => VocabularyEntry(
  id: 'noun.${lemma.toLowerCase()}',
  lemma: lemma,
  article: article,
  plural: plural,
  meaningEn: meaning,
  topicId: topic,
  exampleDe: 'Beispiel.',
  exampleEn: 'Example.',
  level: 'A1',
);

void main() {
  final entries = [
    _entry('Tisch', GermanArticle.der, 'table', plural: 'Tische'),
    _entry('Küche', GermanArticle.die, 'kitchen', plural: 'Küchen'),
    _entry('Apfel', GermanArticle.der, 'apple', plural: 'Äpfel', topic: 'food'),
    _entry('Ärztin', GermanArticle.die, 'doctor', plural: 'Ärztinnen'),
    _entry('Wasser', GermanArticle.das, 'water', topic: 'food'),
  ];

  List<String> lemmas(List<VocabularyEntry> list) =>
      list.map((e) => e.lemma).toList();

  group('filterVocabulary', () {
    test('returns everything sorted when nothing is filtered', () {
      expect(lemmas(filterVocabulary(entries)), [
        'Apfel',
        'Ärztin',
        'Küche',
        'Tisch',
        'Wasser',
      ]);
    });

    test('finds a German word, with or without its article', () {
      expect(lemmas(filterVocabulary(entries, query: 'tisch')), ['Tisch']);
      expect(lemmas(filterVocabulary(entries, query: 'die Küche')), ['Küche']);
    });

    test('finds an English meaning', () {
      expect(lemmas(filterVocabulary(entries, query: 'KITCHEN')), ['Küche']);
    });

    test('finds a plural form', () {
      expect(lemmas(filterVocabulary(entries, query: 'äpfel')), ['Apfel']);
    });

    test('matches umlauts typed without dots or spelled out', () {
      expect(lemmas(filterVocabulary(entries, query: 'kuche')), ['Küche']);
      expect(lemmas(filterVocabulary(entries, query: 'kueche')), ['Küche']);
      expect(lemmas(filterVocabulary(entries, query: 'arztin')), ['Ärztin']);
      expect(lemmas(filterVocabulary(entries, query: 'aerztin')), ['Ärztin']);
    });

    test('filters by topic and combines it with search', () {
      expect(lemmas(filterVocabulary(entries, topicId: 'food')), [
        'Apfel',
        'Wasser',
      ]);
      expect(
        lemmas(filterVocabulary(entries, topicId: 'food', query: 'water')),
        ['Wasser'],
      );
      expect(
        filterVocabulary(entries, topicId: 'food', query: 'table'),
        isEmpty,
      );
    });

    test('ignores surrounding spaces and returns nothing for no match', () {
      expect(lemmas(filterVocabulary(entries, query: '  tisch  ')), ['Tisch']);
      expect(filterVocabulary(entries, query: 'zzz'), isEmpty);
    });

    test('does not change the input list', () {
      final copy = List.of(entries);
      filterVocabulary(entries, query: 'a');
      expect(lemmas(entries), lemmas(copy));
    });
  });

  group('topics', () {
    test('uses learner-friendly labels and a readable fallback', () {
      expect(topicLabel('family_people'), 'Family & people');
      expect(topicLabel('weather_climate'), 'Weather climate');
      expect(topicLabel('home'), 'Home');
    });

    test('counts words per topic, sorted by label', () {
      final options = topicOptions(entries);
      expect(options.map((o) => o.topicId), ['food', 'home']);
      expect(options.map((o) => o.count), [2, 3]);
    });
  });
}
