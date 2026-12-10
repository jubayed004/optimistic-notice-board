import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/utils/localized_number.dart';
import 'package:notice_101/core/utils/relative_time.dart';

void main() {
  // Thursday, 10 Dec 2026, 12:00 on the phone's clock.
  final now = DateTime(2026, 12, 10, 12);

  RelativeTime ago(Duration duration) =>
      relativeTime(now.subtract(duration), now);

  test('under a minute is "just now"', () {
    expect(ago(const Duration(seconds: 30)), (
      key: 'time.justNow',
      count: null,
    ));
  });

  test('under an hour counts minutes', () {
    expect(ago(const Duration(minutes: 12)), (
      key: 'time.minutesAgo',
      count: 12,
    ));
  });

  test('earlier today counts hours', () {
    expect(ago(const Duration(hours: 2, minutes: 15)), (
      key: 'time.hoursAgo',
      count: 2,
    ));
  });

  test('the day before is "yesterday", even if under 24 hours ago', () {
    expect(relativeTime(DateTime(2026, 12, 9, 23), DateTime(2026, 12, 10, 1)), (
      key: 'time.yesterday',
      count: null,
    ));
  });

  test('within the week is the weekday', () {
    // 7 Dec 2026 is a Monday.
    expect(relativeTime(DateTime(2026, 12, 7, 9), now), (
      key: 'time.weekday.mon',
      count: null,
    ));
  });

  test('older counts days', () {
    expect(ago(const Duration(days: 9)), (key: 'time.daysAgo', count: 9));
  });

  test('Bangla digits only in Bangla', () {
    expect(localizeDigits('12 h', 'bn'), '১২ h');
    expect(localizeDigits('12 h', 'en'), '12 h');
  });
}
