import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String chatListTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (messageDate == today) {
      return DateFormat('h:mm a').format(dateTime);
    }
    if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    }
    if (now.difference(dateTime).inDays < 7) {
      return DateFormat('EEE').format(dateTime);
    }
    return DateFormat('MM/dd/yy').format(dateTime);
  }

  static String messageTime(DateTime dateTime) {
    return DateFormat('h:mm a').format(dateTime);
  }

  static String lastSeen(DateTime? dateTime) {
    if (dateTime == null) return 'Offline';
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 2) return 'Online';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM d').format(dateTime);
  }
}
