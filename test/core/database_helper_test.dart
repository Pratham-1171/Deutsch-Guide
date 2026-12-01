import 'package:flutter_test/flutter_test.dart';

import 'package:deutsch_guide/core/database/database_helper.dart';

void main() {
  test('DatabaseHelper exposes one non-null singleton instance', () {
    final first = DatabaseHelper.instance;
    final second = DatabaseHelper.instance;

    expect(first, isNotNull);
    expect(identical(first, second), isTrue);
  });
}
