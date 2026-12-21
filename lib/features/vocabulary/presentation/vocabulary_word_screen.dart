import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/vocabulary_repository.dart';
import '../domain/vocabulary_browser.dart';
import 'vocabulary_screen.dart';

/// Detail view for one reviewed word. Shows only what the catalog records;
/// a missing plural is stated, never guessed.
class VocabularyWordScreen extends ConsumerWidget {
  const VocabularyWordScreen({required this.wordId, super.key});

  final String wordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(
      vocabularyCatalogProvider(vocabularyBrowserLevel),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Word')),
      body: SafeArea(
        child: catalog.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('This word could not be loaded.'),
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
          data: (data) {
            final matches = data.entries.where((e) => e.id == wordId);
            if (matches.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('This word is not in the A1 vocabulary.'),
                ),
              );
            }
            return _WordDetail(entry: matches.first);
          },
        ),
      ),
    );
  }
}

class _WordDetail extends StatelessWidget {
  const _WordDetail({required this.entry});

  final VocabularyEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              '${entry.article.name} ${entry.lemma}',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text(entry.level)),
                Chip(label: Text(topicLabel(entry.topicId))),
              ],
            ),
            const SizedBox(height: 24),
            _Section(
              label: 'English meaning',
              child: Text(entry.meaningEn, style: theme.textTheme.titleMedium),
            ),
            _Section(
              label: 'Plural',
              child: Text(
                entry.plural ?? 'No plural form recorded.',
                style: theme.textTheme.titleMedium,
              ),
            ),
            _Section(
              label: 'Example',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.exampleDe, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(entry.exampleEn),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}
