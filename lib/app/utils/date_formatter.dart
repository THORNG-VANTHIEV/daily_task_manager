import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('MMM d, yyyy • h:mm a');
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _sqliteFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  /// Format a [DateTime] to a readable date string. E.g. Jul 4, 2025.
  static String formatDate(DateTime? date) {
    if (date == null) return '—';
    return _dateFormat.format(date);
  }

  /// Format a [DateTime] to a readable date + time string.
  static String formatDateTime(DateTime? date) {
    if (date == null) return '—';
    return _dateTimeFormat.format(date);
  }

  /// Format a [DateTime] to time only.
  static String formatTime(DateTime? date) {
    if (date == null) return '—';
    return _timeFormat.format(date);
  }

  /// Convert [DateTime] to SQLite-compatible string.
  static String toSqlite(DateTime date) => _sqliteFormat.format(date);

  /// Parse a SQLite date string to [DateTime].
  static DateTime? fromSqlite(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  /// Returns true if the date is today.
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Returns true if the date is overdue (past today).
  static bool isOverdue(DateTime? date) {
    if (date == null) return false;
    return date.isBefore(DateTime.now());
  }
}
