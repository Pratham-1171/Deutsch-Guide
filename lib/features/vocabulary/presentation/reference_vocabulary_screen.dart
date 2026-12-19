import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/reference_vocabulary_repository.dart';

class ReferenceVocabularyScreen extends ConsumerStatefulWidget {
  const ReferenceVocabularyScreen({super.key});

  @override
  ConsumerState<ReferenceVocabularyScreen> createState() =>
      _ReferenceVocabularyScreenState();
}

class _ReferenceVocabularyScreenState
    extends ConsumerState<ReferenceVocabularyScreen> {
  String _search = '';
  String _level = 'All';
  String _topicIndex = 'All';
  bool _onlyWithArticle = false;

  @override
  Widget build(BuildContext context) {
    final catalogue = ref.watch(referenceVocabularyCatalogProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('German Dictionary')),
      body: SafeArea(
        child: catalogue.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 40),
                  const SizedBox(height: 12),
                  const Text('The reference dictionary could not be loaded.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () =>
                        ref.invalidate(referenceVocabularyCatalogProvider),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
          data: _buildCatalogue,
        ),
      ),
    );
  }

  Widget _buildCatalogue(ReferenceVocabularyCatalog catalogue) {
    final entries = catalogue.entries.where((entry) {
      if (_level != 'All' && entry.topic.sourceLevel != _level) {
        return false;
      }
      if (_topicIndex != 'All' &&
          entry.topic != catalogue.topics[int.parse(_topicIndex)]) {
        return false;
      }
      if (_onlyWithArticle && entry.article == null) {
        return false;
      }
      final query = _search.trim().toLowerCase();
      if (query.isEmpty) return true;
      return entry.lemma.toLowerCase().contains(query) ||
          entry.meaningEn.toLowerCase().contains(query) ||
          entry.topic.name.toLowerCase().contains(query) ||
          (entry.article?.contains(query) ?? false);
    }).toList(growable: false);

    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final filterWidth = screenWidth > 720 ? 300.0 : screenWidth - 48;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Reference vocabulary',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This is a read-only reference from the source course '
                      'modules. A1, A2 and B1 are the source labels, not '
                      'editorially certified CEFR levels. The source does not '
                      'supply part of speech, plural forms or example '
                      'sentences. An article is shown only when the source '
                      'provided one.',
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${catalogue.entries.length} words · '
                      '${catalogue.topics.length} topics · '
                      '${catalogue.countWithArticle} with an article',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'This reference data is separate from the curated A1 '
                      'catalogue and is not used by vocabulary review or SRS.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('reference-vocabulary-search'),
              decoration: const InputDecoration(
                labelText: 'Search German or English',
                hintText: 'e.g. Haus, food, teacher',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _search = value),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: filterWidth,
                  child: DropdownButtonFormField<String>(
                    key: const ValueKey('reference-vocabulary-level'),
                    value: _level,
                    decoration: const InputDecoration(
                      labelText: 'Source level',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All levels')),
                      DropdownMenuItem(value: 'A1', child: Text('A1')),
                      DropdownMenuItem(value: 'A2', child: Text('A2')),
                      DropdownMenuItem(value: 'B1', child: Text('B1')),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _level = value);
                    },
                  ),
                ),
                SizedBox(
                  width: filterWidth,
                  child: DropdownButtonFormField<String>(
                    key: const ValueKey('reference-vocabulary-topic'),
                    value: _topicIndex,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Topic',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: 'All',
                        child: Text('All topics'),
                      ),
                      for (var i = 0; i < catalogue.topics.length; i++)
                        DropdownMenuItem(
                          value: '$i',
                          child: Text(
                            '${catalogue.topics[i].name} '
                            '· ${catalogue.topics[i].sourceLevel}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _topicIndex = value);
                    },
                  ),
                ),
              ],
            ),
            SwitchListTile(
              key: const ValueKey('reference-vocabulary-article-filter'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Only entries with an article'),
              value: _onlyWithArticle,
              onChanged: (value) =>
                  setState(() => _onlyWithArticle = value),
            ),
            const SizedBox(height: 4),
            Text(
              '${entries.length} matching entries',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (entries.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: Text('No matching vocabulary found.')),
              )
            else
              for (final entry in entries)
                Card(
                  child: ListTile(
                    title: Text(
                      entry.displayLemma,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.meaningEn),
                          const SizedBox(height: 4),
                          Text(
                            '${entry.topic.name} · '
                            '${entry.topic.sourceLevel} · '
                            'Source #${entry.sourceKey}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    isThreeLine: true,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
