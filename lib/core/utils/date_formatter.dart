import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _dayMonthYear = DateFormat('d MMM yyyy');
  static final DateFormat _dayMonthYearTime = DateFormat('d MMM yyyy, h:mm a');

  static String short(DateTime date) => _dayMonthYear.format(date);

  static String full(DateTime date) => _dayMonthYearTime.format(date);

  /// "2h ago" / "3d ago" style relative label for recents lists.
  static String relative(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    return short(date);
  }
}
