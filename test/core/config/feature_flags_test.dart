import 'package:flutter_test/flutter_test.dart';

import 'package:deutsch_guide/core/config/feature_flags.dart';

void main() {
  test('A2 lessons and SRS are disabled by default', () {
    expect(FeatureFlags.enableA2Lessons, isFalse);
    expect(FeatureFlags.enableSRS, isFalse);
  });
}
