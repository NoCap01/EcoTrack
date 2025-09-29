import 'package:intl/intl.dart';

class DateFormatter {
  // Format date as 'Jan 1, 2023'
  static String formatShortDate(DateTime date) {
    return DateFormat.yMMMd().format(date);
  }

  // Format date as 'January 1, 2023'
  static String formatLongDate(DateTime date) {
    return DateFormat.yMMMMd().format(date);
  }

  // Format date as 'Jan 1, 2023 - 10:30 AM'
  static String formatDateWithTime(DateTime date) {
    return DateFormat('MMM d, yyyy - h:mm a').format(date);
  }

  // Format date as '10:30 AM'
  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  // Format date as 'Monday'
  static String formatDayOfWeek(DateTime date) {
    return DateFormat('EEEE').format(date);
  }

  // Format date as 'Mon'
  static String formatShortDayOfWeek(DateTime date) {
    return DateFormat('E').format(date);
  }

  // Get relative time (e.g., "2 hours ago", "Yesterday", "2 days ago")
  static String getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} ${(difference.inDays / 365).floor() == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} ${(difference.inDays / 30).floor() == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 7) {
      return '${(difference.inDays / 7).floor()} ${(difference.inDays / 7).floor() == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays > 0) {
      return difference.inDays == 1
          ? 'Yesterday'
          : '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  // Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Check if date is yesterday
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  // Get start of day
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // Get end of day
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }
}
