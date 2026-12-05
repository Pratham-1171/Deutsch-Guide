import 'package:flutter/foundation.dart';

/// Metadata for an A2 lesson. Content is intentionally empty until curated
/// A2 units pass editorial and CEFR review.
@immutable
class A2Lesson {
  const A2Lesson({
    required this.id,
    required this.title,
    required this.description,
    this.objectives = const [],
  });

  final String id;
  final String title;
  final String description;
  final List<String> objectives;
}
