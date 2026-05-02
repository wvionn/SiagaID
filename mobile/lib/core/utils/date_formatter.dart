import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _fullFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
  static final DateFormat _dateOnly = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _timeOnly = DateFormat('HH:mm', 'id_ID');
  static final DateFormat _shortFormat = DateFormat('dd/MM/yy HH:mm');

  /// Format DateTime to full date string: "01 Jan 2024, 14:30"
  static String formatFull(DateTime dateTime) {
    return _fullFormat.format(dateTime);
  }

  /// Format DateTime to date only: "01 Jan 2024"
  static String formatDate(DateTime dateTime) {
    return _dateOnly.format(dateTime);
  }

  /// Format DateTime to time only: "14:30"
  static String formatTime(DateTime dateTime) {
    return _timeOnly.format(dateTime);
  }

  /// Format DateTime to short format: "01/01/24 14:30"
  static String formatShort(DateTime dateTime) {
    return _shortFormat.format(dateTime);
  }

  /// Get relative time string: "2 jam lalu", "5 menit lalu"
  static String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 30) {
      return formatDate(dateTime);
    } else if (difference.inDays > 0) {
      return '${difference.inDays} hari lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit lalu';
    } else {
      return 'Baru saja';
    }
  }
}
