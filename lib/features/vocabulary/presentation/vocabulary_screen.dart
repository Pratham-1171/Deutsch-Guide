import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../data/vocabulary_repository.dart';
import '../domain/vocabulary_browser.dart';

/// Level shown by the Vocabulary tab. Only the reviewed A1 catalog exists.
const vocabularyBrowserLevel = 'A1';

/// Browse and search the reviewed A1 learning words. Read-only: this screen
/// never changes progress, review schedules or lessons.
class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  final _search = TextEditingController();
  String? _topicId;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(
      vocabularyCatalogProvider(vocabularyBrowserLevel),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Vocabulary')),
      body: SafeArea(
        child: catalog.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 40),
                  const SizedBox(height: 12),
                  const Text('The vocabulary could not be loaded.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ref.invalidate(
                      vocabularyCatalogProvider(vocabularyBrowserLevel),
                    ),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
          data: _buildBrowser,
        ),
      ),
    );
  }

  Widget _buildBrowser(VocabularyCatalog catalog) {
    final theme = Theme.of(context);
    final results = filterVocabulary(
      catalog.entries,
      query: _search.text,
      topicId: _topicId,
    );
    final topics = topicOptions(catalog.entries);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${catalog.level} vocabulary · ${catalog.entries.length} words',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Reviewed words for learning. To look up any word, '
                          'use the Dictionary.',
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.pushNamed(AppRoutes.dictionary.name),
                        child: const Text('Dictionary'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Search German or English',
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _search.clear();
                                setState(() {});
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('All (${catalog.entries.length})'),
                      selected: _topicId == null,
                      onSelected: (_) => setState(() => _topicId = null),
                    ),
                  ),
                  for (final topic in topics)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${topic.label} (${topic.count})'),
                        selected: _topicId == topic.topicId,
                        onSelected: (_) =>
                            setState(() => _topicId = topic.topicId),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                results.length == 1 ? '1 word' : '${results.length} words',
                style: theme.textTheme.labelLarge,
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const Center(child: Text('No words match your search.'))
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final entry = results[index];
                        return ListTile(
                          title: Text('${entry.article.name} ${entry.lemma}'),
                          subtitle: Text(entry.meaningEn),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.pushNamed(
                            AppRoutes.vocabularyWord.name,
                            pathParameters: {'wordId': entry.id},
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
