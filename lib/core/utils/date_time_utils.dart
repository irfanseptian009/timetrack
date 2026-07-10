import 'package:intl/intl.dart';

/// Date/time formatting helpers. All `format*` methods accept an optional
/// [locale] code ('id' / 'en') so the UI can localize dates; defaults keep the
/// previous behavior for callers that don't pass one.
class DateTimeUtils {
  const DateTimeUtils._();

  static String formatTime(DateTime value, [String? locale]) =>
      DateFormat('HH:mm', locale).format(value);

  static String formatDate(DateTime value, [String? locale]) =>
      DateFormat('EEE, dd MMM', locale).format(value);

  static String formatLongDate(DateTime value, [String? locale]) =>
      DateFormat('EEEE, dd MMMM yyyy', locale).format(value);

  static String formatDateTime(DateTime value, [String? locale]) =>
      DateFormat('dd MMM yyyy, HH:mm', locale).format(value);

  static String formatMonthYear(DateTime value, [String? locale]) =>
      DateFormat('MMMM yyyy', locale).format(value);

  static String formatDuration(Duration duration) {
    final negative = duration.isNegative;
    final abs = duration.abs();
    final hours = abs.inHours;
    final minutes = abs.inMinutes.remainder(60);
    final seconds = abs.inSeconds.remainder(60);
    final text =
        '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    return negative ? '-$text' : text;
  }

  /// Compact human duration, e.g. "6h 12m" / "6j 12m".
  static String formatShortDuration(
    Duration duration, {
    String hours = 'h',
    String minutes = 'm',
  }) {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60);
    if (h <= 0) return '$m$minutes';
    return '$h$hours ${m.toString().padLeft(2, '0')}$minutes';
  }

  static DateTime startOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime startOfWeek(DateTime value) {
    final normalized = startOfDay(value);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
