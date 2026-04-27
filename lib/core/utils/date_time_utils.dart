import 'package:intl/intl.dart';

class DateTimeUtils {
  const DateTimeUtils._();

  static String formatTime(DateTime value) => DateFormat('HH:mm').format(value);

  static String formatDate(DateTime value) => DateFormat('EEE, dd MMM').format(value);

  static String formatDateTime(DateTime value) =>
      DateFormat('dd MMM yyyy, HH:mm').format(value);

  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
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
