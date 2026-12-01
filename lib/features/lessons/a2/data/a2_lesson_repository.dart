import '../domain/a2_lesson.dart';

/// Contract for an offline-first A2 lesson source.
///
/// Implementations can persist bundled lesson metadata/progress through
/// DatabaseHelper and request connectivity-gated work through SyncManager.
/// The current sync manager is only a connectivity skeleton, so this contract
/// deliberately does not claim remote progress synchronisation.
abstract interface class A2LessonRepository {
  Future<List<A2Lesson>> loadLessons();

  Future<A2Lesson?> getLesson(String lessonId);
}

/// Safe empty implementation used until reviewed A2 lesson content is added.
class EmptyA2LessonRepository implements A2LessonRepository {
  const EmptyA2LessonRepository();

  @override
  Future<List<A2Lesson>> loadLessons() async => const [];

  @override
  Future<A2Lesson?> getLesson(String lessonId) async => null;
}
