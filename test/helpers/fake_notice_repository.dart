import 'dart:async';

import 'package:notice_101/features/notices/domain/entities/localized_text.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/entities/notice_feed.dart';
import 'package:notice_101/features/notices/domain/failures/failure.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

Notice testNotice(
  String id, {
  bool isRead = false,
  NoticeCategory category = NoticeCategory.general,
  String? link,
}) => Notice(
  id: id,
  category: category,
  title: LocalizedText(en: 'Title $id', bn: 'শিরোনাম $id'),
  body: LocalizedText(en: 'Body $id', bn: 'বিবরণ $id'),
  // Local times, so "12 h ago" is the same in every time zone the tests run in.
  publishedAt: DateTime(2026, 12, 10),
  isRead: isRead,
  link: link,
);

/// A repository the test drives by hand: every save waits until the test answers it with
/// [succeed] or [fail], so the test can look at the screen state "while the save is running".
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.notices);

  List<Notice> notices;

  /// The next load throws this, once.
  Failure? failNextLoad;

  /// While set, loads wait for it (to see the loading skeleton).
  Completer<void>? holdLoad;

  int loadCalls = 0;
  final List<String> saveCalls = [];
  final List<String> unreadCalls = [];
  int markAllCalls = 0;
  final List<Completer<void>> _saves = [];

  @override
  Future<NoticeFeed> getNotices() async {
    loadCalls++;
    await holdLoad?.future;
    final failure = failNextLoad;
    failNextLoad = null;
    if (failure != null) throw failure;
    return NoticeFeed(serverTime: DateTime(2026, 12, 10, 12), notices: notices);
  }

  @override
  Future<void> markAsRead(String id) {
    saveCalls.add(id);
    return _wait();
  }

  @override
  Future<void> markAsUnread(String id) {
    unreadCalls.add(id);
    return _wait();
  }

  @override
  Future<int> markAllAsRead() async {
    markAllCalls++;
    await _wait();
    return notices.where((notice) => !notice.isRead).length;
  }

  /// Answers the oldest running save with success.
  void succeed() => _saves.removeAt(0).complete();

  /// Answers the oldest running save with [failure].
  void fail([Failure failure = Failure.server]) =>
      _saves.removeAt(0).completeError(failure);

  Future<void> _wait() {
    final completer = Completer<void>();
    _saves.add(completer);
    return completer.future;
  }
}
