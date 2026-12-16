import 'package:deutsch_guide/core/config/feature_flags.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Android-only SRS navigation gate', () {
    test('stays hidden when the SRS feature flag is disabled', () {
      expect(
        isSrsReviewAvailable(
          enabled: false,
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        isFalse,
      );
    });

    test('is available on Android only when explicitly enabled', () {
      expect(
        isSrsReviewAvailable(
          enabled: true,
          isWeb: false,
          platform: TargetPlatform.android,
        ),
        isTrue,
      );
    });

    test('remains hidden on Web even when Android flag is enabled', () {
      expect(
        isSrsReviewAvailable(
          enabled: true,
          isWeb: true,
          platform: TargetPlatform.android,
        ),
        isFalse,
      );
    });

    test('remains hidden on non-Android native platforms', () {
      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.linux,
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.fuchsia,
      ]) {
        expect(
          isSrsReviewAvailable(
            enabled: true,
            isWeb: false,
            platform: platform,
          ),
          isFalse,
          reason: '$platform must not expose the Android-only SRS route',
        );
      }
    });
  });
}
