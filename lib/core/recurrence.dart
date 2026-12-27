import '../data/database/task.dart';
import 'day.dart';

/// The date of occurrence [n] of a series that began on [start]; 0 is [start].
///
/// Counting from the start keeps a task on the 31st on the last day of shorter
/// months, then back on the 31st.
String occurrenceDate(String start, Repeat repeat, int n) {
  final first = parseDay(start);
  switch (repeat) {
    case Repeat.none:
      return start;
    case Repeat.daily:
      return dayKey(addDays(first, n));
    case Repeat.weekly:
      return dayKey(addDays(first, 7 * n));
    case Repeat.monthly:
    case Repeat.yearly:
      final months = first.month - 1 + n * (repeat == Repeat.yearly ? 12 : 1);
      final year = first.year + months ~/ 12;
      final month = months % 12 + 1;
      final lastDay = DateTime(year, month + 1, 0).day;
      final day = first.day < lastDay ? first.day : lastDay;
      return dayKey(DateTime(year, month, day));
  }
}
