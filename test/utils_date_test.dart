// test/utils_date_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_habits/src/utils/date_utils.dart';

void main() {
  test('normalizeDay zeroes time', () {
    final d = normalizeDay(DateTime(2025, 9, 9, 15, 30));
    expect(d.hour, 0);
    expect(d.minute, 0);
  });

  test('ymd formats', () {
    final d = DateTime(2025, 9, 9);
    expect(ymd(d), '2025-09-09');
  });
}