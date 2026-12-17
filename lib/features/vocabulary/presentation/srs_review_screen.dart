import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/srs_service.dart';
import '../data/srs_review_repository.dart';
import '../data/vocabulary_repository.dart';

class SrsReviewScreen extends ConsumerStatefulWidget {
  const SrsReviewScreen({super.key});

  @override
  ConsumerState<SrsReviewScreen> createState() => _SrsReviewScreenState();
}

class _SrsReviewScreenState extends ConsumerState<SrsReviewScreen> {
  final _answer = TextEditingController();
  List<VocabularyEntry> _cards = const [];
  bool _loading = true;
  bool _saving = false;
  bool _revealed = false;
  bool _correct = false;
  String? _error;
  int _completed = 0;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cards = await ref.read(srsReviewRepositoryProvider).loadDueCards();
      if (!mounted) return;
      setState(() {
        _cards = cards;
        _total = cards.length;
        _completed = 0;
        _revealed = false;
        _answer.clear();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'We could not load your review cards. Please try again.';
        _loading = false;
      });
    }
  }

  void _check() {
    if (_cards.isEmpty || _revealed || _answer.text.trim().isEmpty) return;
    setState(() {
      _correct = SrsAnswerGrader.isCorrect(
        submittedAnswer: _answer.text,
        acceptedAnswers: [_cards.first.meaningEn],
      );
      _revealed = true;
    });
  }

  Future<void> _rate(SrsAnswerQuality quality) async {
    if (_cards.isEmpty || !_revealed || _saving) return;
    final card = _cards.first;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await ref.read(srsServiceProvider).recordReview(
            wordId: card.id,
            quality: quality,
          );
      if (saved == null) throw StateError('SRS is disabled.');
      if (!mounted) return;
      setState(() {
        _cards = _cards.skip(1).toList(growable: false);
        _completed++;
        _revealed = false;
        _correct = false;
        _saving = false;
        _answer.clear();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Your review was not saved. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(srsServiceProvider).isEnabled;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Vocabulary review')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: _body(theme, enabled),
          ),
        ),
      ),
    );
  }

  Widget _body(ThemeData theme, bool enabled) {
    if (!enabled) {
      return const _Message(
        icon: Icons.lock_outline,
        title: 'Vocabulary review is turned off',
        message: 'Spaced repetition is not enabled in this build.',
      );
    }
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null && _cards.isEmpty) {
      return _Message(
        icon: Icons.error_outline,
        title: 'Review cards unavailable',
        message: _error!,
        action: FilledButton(onPressed: _load, child: const Text('Try again')),
      );
    }
    if (_cards.isEmpty) {
      return _Message(
        icon: Icons.check_circle_outline,
        title: _total == 0 ? 'No cards due' : 'Review complete',
        message: _total == 0
            ? 'You are all caught up. Check back when more words are due.'
            : 'You reviewed $_completed ${_completed == 1 ? 'word' : 'words'}. '
                'Great work!',
        action: TextButton(
          onPressed: _load,
          child: const Text('Refresh due cards'),
        ),
      );
    }

    final card = _cards.first;
    final progress = _total == 0 ? 0.0 : _completed / _total;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$_completed of $_total reviewed',
                style: theme.textTheme.titleMedium,
              ),
            ),
            Text(
              '${_cards.length} due',
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(value: progress),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'A1 · German noun',
                  style: theme.textTheme.labelMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  '${card.article.name} ${card.lemma}',
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                if (card.plural != null) ...[
                  const SizedBox(height: 8),
                  Text('Plural: ${card.plural!}', textAlign: TextAlign.center),
                ],
                const SizedBox(height: 24),
                TextField(
                  controller: _answer,
                  enabled: !_revealed && !_saving,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _check(),
                  decoration: const InputDecoration(
                    labelText: 'English meaning',
                    hintText: 'Type the meaning in English',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                if (!_revealed)
                  FilledButton(
                    onPressed: _answer.text.trim().isEmpty ? null : _check,
                    child: const Text('Check answer'),
                  ),
                if (_revealed) ...[
                  Text(
                    _correct
                        ? 'Correct!'
                        : 'Not quite. Review the answer below.',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: _correct
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    card.meaningEn,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    card.exampleDe,
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(card.exampleEn, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  Text(
                    'How well did you remember?',
                    style: theme.textTheme.titleSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _rateButton('Again', SrsAnswerQuality.again),
                      _rateButton('Hard', SrsAnswerQuality.hard),
                      _rateButton('Good', SrsAnswerQuality.good),
                      _rateButton('Easy', SrsAnswerQuality.easy),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ],
        if (_saving) ...[
          const SizedBox(height: 12),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }

  Widget _rateButton(String label, SrsAnswerQuality quality) {
    return OutlinedButton(
      onPressed: _saving ? null : () => _rate(quality),
      child: Text(label),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
