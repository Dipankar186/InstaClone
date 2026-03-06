import 'package:intl/intl.dart';

class TimeFormatter {
  static String formatTimeFromTimestamp(int timestamp) {
    if (timestamp == 0) return '';
    
    DateTime postTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    Duration diff = DateTime.now().difference(postTime);

    if (diff.inSeconds < 60) {
      return "Just now";
    } else if (diff.inMinutes < 60) {
      return "${diff.inMinutes} min ago";
    } else if (diff.inHours < 24) {
      return "${diff.inHours} hr ago";
    } else if (diff.inDays < 7) {
      return "${diff.inDays} days ago";
    } else {
      return DateFormat('MMM d, yyyy').format(postTime);
    }
  }
}
