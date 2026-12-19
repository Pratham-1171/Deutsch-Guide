import 'package:deutsch_guide/core/config/feature_flags.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool available(
    TargetPlatform platform, {
    bool enabled = true,
    bool isWeb = false,
  }) {
    return isSrsReviewAvailable(
      enabled: enabled,
      isWeb: isWeb,
      platform: platform,
    );
  }

  test('stays hidden when the SRS feature flag is disabled', () {
    for (final platform in TargetPlatform.values) {
      expect(available(platform, enabled: false), isFalse);
      expect(available(platform, enabled: false, isWeb: true), isFalse);
    }
  });

  test('is available on Android, Windows and Web when enabled', () {
    expect(available(TargetPlatform.android), isTrue);
    expect(available(TargetPlatform.windows), isTrue);
    for (final platform in TargetPlatform.values) {
      expect(available(platform, isWeb: true), isTrue);
    }
  });

  test('remains hidden on platforms without configured storage', () {
    for (final platform in [
      TargetPlatform.iOS,
      TargetPlatform.linux,
      TargetPlatform.macOS,
      TargetPlatform.fuchsia,
    ]) {
      expect(available(platform), isFalse, reason: '$platform');
    }
  });
}
