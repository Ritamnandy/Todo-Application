import 'package:intl/intl.dart';

/// Shared date/time formatting helpers.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _displayDate = DateFormat('MMM d, yyyy');
  static final DateFormat _displayDateTime = DateFormat('MMM d, yyyy • h:mm a');
  static final DateFormat _dayName = DateFormat('EEEE');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');

  /// Formats a date as "MMM d, yyyy" (e.g. Nov 23, 2026).
  static String formatDate(DateTime date) => _displayDate.format(date);

  /// Formats a date and time as "MMM d, yyyy • h:mm a".
  static String formatDateTime(DateTime date) => _displayDateTime.format(date);

  /// Returns the weekday name (e.g. "Monday").
  static String dayName(DateTime date) => _dayName.format(date);

  /// Parses a "yyyy-MM-dd" string into a [DateTime].
  static DateTime? parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return _isoDate.parse(value);
    } catch (_) {
      return null;
    }
  }

  /// Serializes a [DateTime] to "yyyy-MM-dd".
  static String? formatDateIso(DateTime? date) =>
      date == null ? null : _isoDate.format(date);

  /// Returns true if [date] is today.
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Returns true if [date] is in the future relative to today.
  static bool isFuture(DateTime date) {
    final now = DateTime.now();
    return date.isAfter(DateTime(now.year, now.month, now.day));
  }

  /// Returns true if the due date has passed and the task is not completed.
  static bool isOverdue(DateTime? dueDate, bool isCompleted) {
    if (dueDate == null || isCompleted) return false;
    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    return dueDate.isBefore(today);
  }
}
