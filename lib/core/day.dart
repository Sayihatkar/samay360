/// Calendar-date helpers. Due dates are stored as `yyyy-MM-dd` text so that a
/// change of time zone never moves a task to another day.
String dayKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Parses a [dayKey] back into a date at local midnight.
DateTime parseDay(String key) => DateTime.parse(key);

/// Adds calendar days. Unlike adding a [Duration], this is not affected by
/// daylight saving changes.
DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// Times of day are stored as `HH:mm` text.
String timeKey(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
