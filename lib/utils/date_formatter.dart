import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  static String format(DateTime date) {
    return _dateFormat.format(date);
  }

  static String formatNullable(DateTime? date) {
    if (date == null) return '';
    return _dateFormat.format(date);
  }

  /// Calculates exact calendar days until [dueDate] relative to [reference] (defaults to today).
  /// Negative values mean overdue; 0 means due today; positive values mean due in N days.
  static int daysUntilDue(DateTime dueDate, [DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final todayUtc = DateTime.utc(now.year, now.month, now.day);
    final dueUtc = DateTime.utc(dueDate.year, dueDate.month, dueDate.day);
    return dueUtc.difference(todayUtc).inDays;
  }
}
