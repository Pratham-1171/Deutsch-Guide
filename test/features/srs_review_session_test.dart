import 'dart:async';

import 'package:deutsch_guide/core/services/srs_service.dart';
import 'package:deutsch_guide/features/vocabulary/data/srs_review_repository.dart';
import 'package:deutsch_guide/features/vocabulary/data/vocabulary_repository.dart';
import 'package:deutsch_guide/features/vocabulary/presentation/srs_review_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// In-memory fakes keep session-state tests free of real asset and database work.
class _FakeRepository implements SrsReviewRepository {
  _FakeRepository(this.load);

  Future<List<VocabularyEntry>> Function() load;
  int loads = 0;

  @override
  Future<List<VocabularyEntry>> loadDueCards({DateTime? now}) {
    loads++;
    return load();
  }
}

class _FakeService implements SrsService {
  final saved = <(String, SrsAnswerQuality)>[];
  bool fail = false;

  @override
  bool get isEnabled => true;

  @override
  Future<SrsReviewSchedule?> recordReview({
    required String wordId,
    required SrsAnswerQuality quality,
    DateTime? now,
  }) async {
    if (fail) throw StateError('write failed');
    saved.add((wordId, quality));
    final at = DateTime.utc(2026);
    return SrsReviewSchedule(
      wordId: wordId,
      leitnerBox: 1,
      intervalDays: 1,
      reviewCount: 1,
      lastReviewedAt: at,
      nextReviewDate: at,
      quality: quality,
    );
  }

  @override
  Future<List<Map<String, Object?>>> getDueVocabulary({DateTime? now}) async =>
      const [];
}

// Test fixtures only; these are not curriculum content.
VocabularyEntry _card(String id) => VocabularyEntry(
      id: id,
      lemma: 'Wort $id',
      article: GermanArticle.das,
      plural: null,
      meaningEn: 'meaning $id',
      topicId: 'test',
      exampleDe: 'Beispiel $id',
      exampleEn: 'Example $id',
      level: 'A1',
    );

void main() {
  Future<void> open(
    WidgetTester tester,
    _FakeRepository repository,
    _FakeService service,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          srsServiceProvider.overrideWithValue(service),
          srsReviewRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(home: SrsReviewScreen()),
      ),
    );
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, String value) async {
    await tester.enterText(find.byType(TextField), value);
    await tester.pump();
    await tapText(tester, 'Check answer');
  }

  testWidgets('shows loading, then the empty queue', (tester) async {
    final pending = Completer<List<VocabularyEntry>>();
    await open(tester, _FakeRepository(() => pending.future), _FakeService());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete(const []);
    await tester.pumpAndSettle();

    expect(find.text('No cards due'), findsOneWidget);
  });

  testWidgets('recovers from a load error', (tester) async {
    final repository = _FakeRepository(() async => throw StateError('load'));
    await open(tester, repository, _FakeService());
    await tester.pumpAndSettle();

    expect(find.text('Review cards unavailable'), findsOneWidget);
    repository.load = () async => [_card('a')];
    await tapText(tester, 'Try again');

    expect(find.text('das Wort a'), findsOneWidget);
  });

  testWidgets('completes a session and resets on refresh', (tester) async {
    final repository = _FakeRepository(() async => [_card('a'), _card('b')]);
    final service = _FakeService();
    await open(tester, repository, service);
    await tester.pumpAndSettle();

    expect(find.text('0 of 2 reviewed'), findsOneWidget);
    expect(find.text('2 due'), findsOneWidget);

    await answer(tester, 'wrong');
    expect(find.text('Not quite. Review the answer below.'), findsOneWidget);
    expect(find.text('meaning a'), findsOneWidget);
    await tapText(tester, 'Again');

    expect(find.text('1 of 2 reviewed'), findsOneWidget);
    await answer(tester, 'meaning b');
    await tapText(tester, 'Easy');

    expect(find.text('Review complete'), findsOneWidget);
    expect(find.text('You reviewed 2 words. Great work!'), findsOneWidget);
    expect(service.saved, [
      ('a', SrsAnswerQuality.again),
      ('b', SrsAnswerQuality.easy),
    ]);

    repository.load = () async => [_card('c')];
    await tapText(tester, 'Refresh due cards');

    expect(repository.loads, 2);
    expect(find.text('0 of 1 reviewed'), findsOneWidget);
  });

  testWidgets('keeps the card when saving fails', (tester) async {
    final service = _FakeService()..fail = true;
    await open(tester, _FakeRepository(() async => [_card('a')]), service);
    await tester.pumpAndSettle();

    await answer(tester, 'meaning a');
    await tapText(tester, 'Good');

    expect(
      find.text('Your review was not saved. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('das Wort a'), findsOneWidget);

    service.fail = false;
    await tapText(tester, 'Good');

    expect(find.text('You reviewed 1 word. Great work!'), findsOneWidget);
  });
}
