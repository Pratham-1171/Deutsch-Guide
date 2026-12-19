import 'dart:convert';

import 'package:archive/archive.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Read-only vocabulary imported from the preserved reference course bundle.
///
/// This catalogue is deliberately separate from the curated learner catalogue. It
/// does not provide POS, plural forms or examples and must not be enrolled in
/// the curated A1 catalogue or SRS.
class ReferenceVocabularyTopic {
  const ReferenceVocabularyTopic({
    required this.name,
    required this.sourceLevel,
  });

  final String name;
  final String sourceLevel;

  factory ReferenceVocabularyTopic.fromJson(Object? value) {
    if (value is! List ||
        value.length != 2 ||
        value[0] is! String ||
        value[1] is! String) {
      throw const FormatException('Invalid reference vocabulary topic.');
    }
    final level = value[1] as String;
    if (!_supportedSourceLevels.contains(level)) {
      throw FormatException('Unsupported source level: $level.');
    }
    return ReferenceVocabularyTopic(
      name: value[0] as String,
      sourceLevel: level,
    );
  }
}

class ReferenceVocabularyEntry {
  const ReferenceVocabularyEntry({
    required this.sourceKey,
    required this.article,
    required this.lemma,
    required this.meaningEn,
    required this.topic,
  });

  final int sourceKey;
  final String? article;
  final String lemma;
  final String meaningEn;
  final ReferenceVocabularyTopic topic;

  String get displayLemma => article == null ? lemma : '$article $lemma';

  factory ReferenceVocabularyEntry.fromJson(
    Object? value,
    List<ReferenceVocabularyTopic> topics,
  ) {
    if (value is! List ||
        value.length != 5 ||
        value[0] is! int ||
        (value[1] != null && value[1] is! String) ||
        value[2] is! String ||
        value[3] is! String ||
        value[4] is! int) {
      throw const FormatException('Invalid reference vocabulary entry.');
    }

    final article = value[1] as String?;
    if (article != null && !_supportedArticles.contains(article)) {
      throw FormatException('Unsupported source article: $article.');
    }

    final topicIndex = value[4] as int;
    if (topicIndex < 0 || topicIndex >= topics.length) {
      throw const FormatException(
        'Reference vocabulary entry has an invalid topic index.',
      );
    }

    final lemma = value[2] as String;
    final meaning = value[3] as String;
    if (lemma.trim().isEmpty || meaning.trim().isEmpty) {
      throw const FormatException(
        'Reference vocabulary lemma and meaning must not be empty.',
      );
    }

    return ReferenceVocabularyEntry(
      sourceKey: value[0] as int,
      article: article,
      lemma: lemma,
      meaningEn: meaning,
      topic: topics[topicIndex],
    );
  }
}

class ReferenceVocabularyCatalog {
  const ReferenceVocabularyCatalog({
    required this.source,
    required this.topics,
    required this.entries,
  });

  final Map<String, Object?> source;
  final List<ReferenceVocabularyTopic> topics;
  final List<ReferenceVocabularyEntry> entries;

  int get countWithArticle =>
      entries.where((entry) => entry.article != null).length;

  factory ReferenceVocabularyCatalog.fromJson(Map<String, dynamic> json) {
    if (json['schemaVersion'] != 1 || json['referenceOnly'] != true) {
      throw const FormatException(
        'Unsupported reference vocabulary catalogue version.',
      );
    }

    final sourceValue = json['source'];
    final topicsValue = json['topics'];
    final entriesValue = json['entries'];
    if (sourceValue is! Map ||
        topicsValue is! List ||
        entriesValue is! List) {
      throw const FormatException('Invalid reference vocabulary catalogue.');
    }

    final topics = topicsValue
        .map(ReferenceVocabularyTopic.fromJson)
        .toList(growable: false);
    if (topics.isEmpty) {
      throw const FormatException('Reference vocabulary topics are empty.');
    }

    final entries = entriesValue
        .map((value) => ReferenceVocabularyEntry.fromJson(value, topics))
        .toList(growable: false);
    if (entries.isEmpty) {
      throw const FormatException('Reference vocabulary entries are empty.');
    }

    final keys = <int>{};
    for (final entry in entries) {
      if (!keys.add(entry.sourceKey)) {
        throw FormatException(
          'Duplicate reference source key: ${entry.sourceKey}.',
        );
      }
    }

    final source = sourceValue.cast<String, Object?>();
    if (source['recordCount'] != entries.length ||
        source['topicCount'] != topics.length) {
      throw const FormatException(
        'Reference vocabulary source counts do not match the payload.',
      );
    }

    return ReferenceVocabularyCatalog(
      source: source,
      topics: topics,
      entries: entries,
    );
  }
}

const _referenceVocabularyParts = <String>[
  'assets/learning_content/v1/reference_vocabulary_v1.segment00.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment01.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment02.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment03.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment04.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment05.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment06.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment07.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment08.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment09.b64',
  'assets/learning_content/v1/reference_vocabulary_v1.segment10.b64',
];

const _supportedArticles = {'der', 'die', 'das'};
const _supportedSourceLevels = {'A1', 'A2', 'B1'};

class ReferenceVocabularyRepository {
  const ReferenceVocabularyRepository();

  Future<ReferenceVocabularyCatalog> load() async {
    final parts = await Future.wait(
      _referenceVocabularyParts.map(rootBundle.loadString),
    );
    final compressed = base64.decode(parts.join());
    final jsonBytes = GZipDecoder().decodeBytes(compressed, verify: true);
    final decoded = jsonDecode(utf8.decode(jsonBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Reference vocabulary root must be a JSON object.',
      );
    }
    return ReferenceVocabularyCatalog.fromJson(decoded);
  }
}

final referenceVocabularyRepositoryProvider =
    Provider<ReferenceVocabularyRepository>(
      (ref) => const ReferenceVocabularyRepository(),
    );

final referenceVocabularyCatalogProvider =
    FutureProvider<ReferenceVocabularyCatalog>((ref) {
      return ref.watch(referenceVocabularyRepositoryProvider).load();
    });
