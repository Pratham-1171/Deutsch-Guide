import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Compile-time switches for features that are not ready for every build.
class FeatureFlags {
  const FeatureFlags._();

  static const bool teacherWorkspace = bool.fromEnvironment(
    'FF_TEACHER',
    defaultValue: true,
  );
  static const bool speaking = bool.fromEnvironment(
    'FF_SPEAKING',
    defaultValue: false,
  );
  static const bool enableA2Lessons = bool.fromEnvironment(
    'FF_A2_LESSONS',
    defaultValue: false,
  );
  static const bool enableSRS = bool.fromEnvironment(
    'FF_SRS',
    defaultValue: false,
  );

  /// SRS review is offered where local database storage is configured:
  /// Android, Web and Windows.
  static bool get showSrsReview => isSrsReviewAvailable(
    enabled: enableSRS,
    isWeb: kIsWeb,
    platform: defaultTargetPlatform,
  );
}

/// Pure platform gate so the supported-platform policy can be tested.
bool isSrsReviewAvailable({
  required bool enabled,
  required bool isWeb,
  required TargetPlatform platform,
}) {
  return enabled &&
      (isWeb ||
          platform == TargetPlatform.android ||
          platform == TargetPlatform.windows);
}
