import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import 'localized_number.dart';

/// A translation key, and the number to put in its `{}` (if it has one).
typedef RelativeTime = ({String key, int? count});

const _weekdays = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

/// How long ago [then] was, as seen at [now]: the wireframe's "2 h ago", "Yesterday", "Mon".
///
/// - under a minute: "Just now"
/// - under an hour: "12 min ago"
/// - earlier today: "3 h ago"
/// - the day before: "Yesterday"
/// - within the week: the weekday ("Mon")
/// - older: "9 days ago"
///
/// Days are counted on the phone's calendar, so 23:00 yesterday is "Yesterday" at 01:00.
RelativeTime relativeTime(DateTime then, DateTime now) {
  final elapsed = now.difference(then);
  if (elapsed < const Duration(minutes: 1)) {
    return (key: 'time.justNow', count: null);
  }
  if (elapsed < const Duration(hours: 1)) {
    return (key: 'time.minutesAgo', count: elapsed.inMinutes);
  }

  final localThen = then.toLocal();
  final days = _calendarDaysBetween(localThen, now.toLocal());
  return switch (days) {
    0 => (key: 'time.hoursAgo', count: elapsed.inHours),
    1 => (key: 'time.yesterday', count: null),
    < 7 => (
      key: 'time.weekday.${_weekdays[localThen.weekday - 1]}',
      count: null,
    ),
    _ => (key: 'time.daysAgo', count: days),
  };
}

int _calendarDaysBetween(DateTime a, DateTime b) {
  // UTC dates, so a daylight-saving change never makes a day 23 or 25 hours long.
  final dayA = DateTime.utc(a.year, a.month, a.day);
  final dayB = DateTime.utc(b.year, b.month, b.day);
  return dayB.difference(dayA).inDays;
}

extension RelativeTimeText on BuildContext {
  /// [relativeTime], translated, with Bangla digits in Bangla.
  String relativeTimeText(DateTime then, DateTime now) {
    final (:key, :count) = relativeTime(then, now);
    // `this.tr`, not `tr`: the plain `tr` is easy_localization's top-level function, which does
    // not rebuild the widget when the language changes.
    return count == null ? this.tr(key) : this.tr(key, args: [number(count)]);
  }
}
