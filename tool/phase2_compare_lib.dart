// Phase 2 A1 comparison rules. Pure Dart; this module never approves or
// imports source records. All comparison rows remain review evidence.
class SourceRecord {
  const SourceRecord({
    required this.n,
    required this.article,
    required this.de,
    required this.en,
    required this.topic,
    required this.level,
  });

  final int n;
  final String? article;
  final String de;
  final String en;
  final String topic;
  final String level;

  /// The source has no POS field. This means only "article-bearing".
  bool get hasSourceArticle => article != null;
}

class AppRecord {
  const AppRecord({
    required this.id,
    required this.lemma,
    required this.article,
    required this.meaningEn,
    required this.topicId,
    required this.level,
  });

  final String id;
  final String lemma;
  final String article;
  final String meaningEn;
  final String topicId;
  final String level;
}

/// Provisional topic links. These raise review flags; they do not map or
/// rewrite topics.
const provisionalTopicMap = <String, Set<String>>{
  'family_people': {'Family & People', 'More Professions'},
  'food_drink': {
    'Food & Drink',
    'More Food & Cooking',
    'More Kitchen & Dining Items',
    'Herbs, Spices, Trees & Flowers',
  },
  'home': {
    'Home & Household',
    'More Household & Daily Objects',
    'Bathroom & Daily Routine',
  },
  'places_transport': {
    'City & Places',
    'Travel & Transportation',
    'Vehicles & Car Parts',
    'Public Transport & Airport Detail',
  },
  'time_calendar': {'Time & Calendar', 'More Time & Frequency Expressions'},
  'school_learning': {
    'School & Education',
    'School Subjects & Academic Fields',
  },
  'personal_information': {
    'Pronouns, Question Words & Basics',
    'Everyday Expressions & Small Talk',
    'Countries, Nationalities & Languages',
    'Family & People',
  },
};

/// Conservative spelling key: case, spaces and hyphens are ignored and
/// German umlauts/ß are transliterated. It only flags possible variants.
String variantKey(String value) {
  final out = StringBuffer();
  for (final rune in value.trim().toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    out.write(switch (char) {
      'ä' => 'ae',
      'ö' => 'oe',
      'ü' => 'ue',
      'ß' => 'ss',
      ' ' || '-' => '',
      _ => char,
    });
  }
  return out.toString();
}

/// Splits comparable gloss fragments and removes editorial parentheticals.
/// This is a comparison heuristic, not a semantic equivalence engine.
List<String> meaningParts(String meaning) => meaning
    .split(RegExp(r'\s*[/;,]\s*'))
    .map((part) => part.replaceAll(RegExp(r'\(.*?\)'), '').trim().toLowerCase())
    .where((part) => part.isNotEmpty)
    .toList();

const classMeaningCovered = 'meaning_coverage_match';
const classArticle = 'article_disagreement';
const classMeaning = 'meaning_disagreement';
const classVariant = 'possible_orthographic_variant';
const classAppOnly = 'app_only';

class AppComparison {
  const AppComparison({
    required this.app,
    required this.classification,
    required this.flags,
    required this.sources,
  });

  final AppRecord app;
  final String classification;
  final List<String> flags;
  final List<SourceRecord> sources;
}

bool _containsMeaningOverlap(String appMeaning, String sourceMeaning) {
  final appParts = meaningParts(appMeaning).toSet();
  final sourceParts = meaningParts(sourceMeaning).toSet();
  return appParts.intersection(sourceParts).isNotEmpty;
}

bool _appMeaningCoveredBySource(String appMeaning, String sourceMeaning) {
  final appParts = meaningParts(appMeaning).toSet();
  final sourceParts = meaningParts(sourceMeaning).toSet();
  return appParts.isNotEmpty && appParts.every(sourceParts.contains);
}

bool _hasParentheticalNuance(String appMeaning, String sourceMeaning) {
  final appHasParenthetical =
      appMeaning.contains('(') && appMeaning.contains(')');
  final sourceHasParenthetical =
      sourceMeaning.contains('(') && sourceMeaning.contains(')');
  final appParts = meaningParts(appMeaning).toSet();
  final sourceParts = meaningParts(sourceMeaning).toSet();
  return appHasParenthetical &&
      !sourceHasParenthetical &&
      appParts.difference(sourceParts).isEmpty &&
      sourceParts.difference(appParts).isEmpty;
}

AppComparison compareAppRecord(AppRecord app, List<SourceRecord> source) {
  final flags = <String>[];
  final sameLemma = source
      .where(
        (candidate) =>
            candidate.hasSourceArticle &&
            candidate.de.toLowerCase() == app.lemma.toLowerCase(),
      )
      .toList(growable: false);

  var classification = classAppOnly;
  var chosen = <SourceRecord>[];

  if (sameLemma.isNotEmpty) {
    final sameArticle = sameLemma
        .where((candidate) => candidate.article == app.article)
        .toList();
    if (sameArticle.isEmpty) {
      classification = classArticle;
      chosen = sameLemma;
    } else {
      chosen = sameArticle;
      final matching = sameArticle
          .where(
            (candidate) =>
                _appMeaningCoveredBySource(app.meaningEn, candidate.en),
          )
          .toList();
      if (matching.isNotEmpty) {
        classification = classMeaningCovered;
        chosen = matching;
        final appParts = meaningParts(app.meaningEn).toSet();
        if (matching.any(
          (candidate) =>
              meaningParts(candidate.en)
                  .toSet()
                  .difference(appParts)
                  .isNotEmpty,
        )) {
          flags.add('source_has_additional_senses');
        }
        if (matching.any(
          (candidate) => _hasParentheticalNuance(app.meaningEn, candidate.en),
        )) {
          flags.add('meaning_nuance');
        }
      } else {
        classification = classMeaning;
        if (!sameArticle.any(
          (candidate) => _containsMeaningOverlap(app.meaningEn, candidate.en),
        )) {
          flags.add('no_gloss_overlap');
        }
      }
    }
    if (chosen.length > 1) flags.add('multiple_source_records');
  } else {
    final key = variantKey(app.lemma);
    final variants = source
        .where(
          (candidate) =>
              candidate.hasSourceArticle && variantKey(candidate.de) == key,
        )
        .toList(growable: false);
    if (variants.isNotEmpty) {
      classification = classVariant;
      chosen = variants;
    }
  }

  if (chosen.any((candidate) => candidate.level != app.level)) {
    flags.add('level_disagreement');
  }
  final provisionalTopics = provisionalTopicMap[app.topicId];
  if (chosen.isNotEmpty &&
      provisionalTopics != null &&
      !chosen.any((candidate) => provisionalTopics.contains(candidate.topic))) {
    flags.add('topic_differs_from_provisional_map');
  }

  return AppComparison(
    app: app,
    classification: classification,
    flags: flags,
    sources: chosen,
  );
}

/// Article-bearing A1 source candidates not already represented by the same
/// lemma/article pair. No POS inference is made.
List<SourceRecord> sourceOnlyCandidates(
  List<SourceRecord> source,
  List<AppRecord> app, {
  required String level,
}) {
  final covered = {
    for (final record in app) '${record.article}|${record.lemma.toLowerCase()}',
  };
  return source
      .where(
        (record) =>
            record.hasSourceArticle &&
            record.level == level &&
            !covered.contains('${record.article}|${record.de.toLowerCase()}'),
      )
      .toList(growable: false);
}

/// Quality flags inside the source. Repeated rows and article splits are not
/// deduplicated because they can represent different senses or homonyms.
Map<String, List<SourceRecord>> sourceInternalIssues(
  List<SourceRecord> source,
) {
  final articleBearing = source
      .where((record) => record.hasSourceArticle)
      .toList(growable: false);
  final byLemma = <String, List<SourceRecord>>{};
  for (final record in articleBearing) {
    byLemma.putIfAbsent(record.de.toLowerCase(), () => []).add(record);
  }

  final repeated = <SourceRecord>[];
  final articleSplit = <SourceRecord>[];
  for (final group in byLemma.values) {
    if (group.length < 2) continue;
    if (group.map((record) => record.article).toSet().length > 1) {
      articleSplit.addAll(group);
    } else {
      repeated.addAll(group);
    }
  }

  return {
    'same_lemma_and_article_repeated': repeated,
    'same_lemma_different_articles': articleSplit,
    'lemma_has_unusual_characters': articleBearing
        .where((record) => RegExp(r'[/,()]|\s').hasMatch(record.de))
        .toList(growable: false),
  };
}
