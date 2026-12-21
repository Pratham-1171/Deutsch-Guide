import '../data/vocabulary_repository.dart';

/// Learner-friendly names for the topic IDs used in the curated catalog.
/// Unknown IDs fall back to a readable version of the ID itself.
const _topicLabels = {
  'family_people': 'Family & people',
  'food_drink': 'Food & drink',
  'home': 'Home',
  'places_transport': 'Places & transport',
  'time_calendar': 'Time & calendar',
  'school_learning': 'School & learning',
  'personal_information': 'Personal information',
};

String topicLabel(String topicId) {
  final known = _topicLabels[topicId];
  if (known != null) return known;
  final words = topicId.split('_').where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return topicId;
  final text = words.join(' ');
  return '${text[0].toUpperCase()}${text.substring(1)}';
}

/// Lowercases and drops umlaut dots (ä→a, ß→ss) so "kuche" finds "Küche".
String asciiFold(String text) => _fold(text, expandUmlauts: false);

/// Lowercases and spells umlauts out (ä→ae, ß→ss) so "kueche" finds "Küche".
String expandedFold(String text) => _fold(text, expandUmlauts: true);

String _fold(String text, {required bool expandUmlauts}) {
  final out = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final ch = String.fromCharCode(rune);
    out.write(switch (ch) {
      'ä' => expandUmlauts ? 'ae' : 'a',
      'ö' => expandUmlauts ? 'oe' : 'o',
      'ü' => expandUmlauts ? 'ue' : 'u',
      'ß' => 'ss',
      _ => ch,
    });
  }
  return out.toString();
}

bool _matches(String haystack, String query) {
  return haystack.toLowerCase().contains(query.toLowerCase()) ||
      asciiFold(haystack).contains(asciiFold(query)) ||
      expandedFold(haystack).contains(expandedFold(query));
}

/// Words sorted alphabetically by lemma, ignoring umlaut dots.
List<VocabularyEntry> sortedByLemma(Iterable<VocabularyEntry> entries) {
  final sorted = entries.toList();
  sorted.sort((a, b) {
    final byFold = asciiFold(a.lemma).compareTo(asciiFold(b.lemma));
    return byFold != 0 ? byFold : a.lemma.compareTo(b.lemma);
  });
  return sorted;
}

/// Filters by search text (German word with article, English meaning or
/// plural) and by topic. Both filters are optional.
List<VocabularyEntry> filterVocabulary(
  Iterable<VocabularyEntry> entries, {
  String query = '',
  String? topicId,
}) {
  final text = query.trim();
  final result = entries.where((entry) {
    if (topicId != null && entry.topicId != topicId) return false;
    if (text.isEmpty) return true;
    return _matches('${entry.article.name} ${entry.lemma}', text) ||
        _matches(entry.meaningEn, text) ||
        (entry.plural != null && _matches(entry.plural!, text));
  });
  return sortedByLemma(result);
}

class TopicOption {
  const TopicOption({
    required this.topicId,
    required this.label,
    required this.count,
  });

  final String topicId;
  final String label;
  final int count;
}

/// Topics present in [entries], with word counts, sorted by label.
List<TopicOption> topicOptions(Iterable<VocabularyEntry> entries) {
  final counts = <String, int>{};
  for (final entry in entries) {
    counts[entry.topicId] = (counts[entry.topicId] ?? 0) + 1;
  }
  final options = [
    for (final e in counts.entries)
      TopicOption(topicId: e.key, label: topicLabel(e.key), count: e.value),
  ];
  options.sort((a, b) => a.label.compareTo(b.label));
  return options;
}
