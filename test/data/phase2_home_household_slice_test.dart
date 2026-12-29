import 'package:flutter_test/flutter_test.dart';

import '../support/home_household_slice.dart';

// Guards the editorially approved Home & Household slice-1 records and their
// provenance. These data files are not read by the app; a separate PR imports
// them. See docs/PHASE_2_CHUNK3_HOME_HOUSEHOLD_EDITORIAL_REVIEW.md.
void main() {
  final results = checkHomeHouseholdSlice();

  for (final check in const [
    'scope',
    'v1_contract',
    'additive',
    'combined_catalog',
    'provenance',
    'manifest_schema',
    'source_match',
    'editorial',
    'deferred',
  ]) {
    test('slice check: $check', () {
      expect(results[check] ?? const <String>[], isEmpty);
    });
  }
}
