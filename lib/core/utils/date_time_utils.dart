import 'package:intl/intl.dart';
import '../models/app_models.dart';

class DateTimeUtils {
  DateTimeUtils._();

  static final DateFormat shortDate = DateFormat('MMM d, y');
  static final DateFormat timeFormat = DateFormat('hh:mm a');
  static final DateFormat dateTimeFormat = DateFormat('MMM d, hh:mm a');

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isToday(DateTime dt) => isSameDay(dt, DateTime.now());

  static DateTime nextOccurrence(DateTime base, RepeatRule rule) {
    switch (rule) {
      case RepeatRule.none:
        return base;
      case RepeatRule.daily:
        return base.add(const Duration(days: 1));
      case RepeatRule.weekly:
        return base.add(const Duration(days: 7));
      case RepeatRule.monthly:
        final nextMonth = base.month == 12 ? 1 : base.month + 1;
        final nextYear = base.month == 12 ? base.year + 1 : base.year;
        final maxDay = DateTime(nextYear, nextMonth + 1, 0).day;
        final day = base.day > maxDay ? maxDay : base.day;
        return DateTime(
          nextYear,
          nextMonth,
          day,
          base.hour,
          base.minute,
        );
    }
  }

  static int stableNotificationId(String seed) {
    var hash = 0x811c9dc5;
    for (final code in seed.codeUnits) {
      hash ^= code;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }
}
