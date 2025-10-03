// lib/src/utils/date_utils.dart
DateTime normalizeDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

String ymd(DateTime dt) => '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

Iterable<DateTime> lastNDays(int n, {DateTime? from}) sync* {
  final start = normalizeDay(from ?? DateTime.now());
  for (int i = 0; i < n; i++) {
    yield start.subtract(Duration(days: i));
  }
}