import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/failures/failure.dart';
import '../../domain/repositories/notice_repository.dart';
import 'notices_state.dart';

part 'notices_controller.g.dart';

/// Riverpod 3 retries a failed provider on its own by default. Here a failed load must stay on
/// screen as the error state until the user taps Retry, so: no automatic retries.
Duration? _noRetry(int retryCount, Object error) => null;

/// Loads the notices and saves reads, optimistically.
///
/// Save methods return the [Failure] when the save did not go through (the screen shows a
/// snackbar with Retry), or null when it went through or there was nothing to do.
@Riverpod(keepAlive: true, retry: _noRetry)
class NoticesController extends _$NoticesController {
  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticesState> build() {
    // Watch, so a different repository (a test override) rebuilds the controller.
    ref.watch(noticeRepositoryProvider);
    return _load();
  }

  /// The error screen's Retry: load again from scratch, showing the skeleton.
  Future<void> retry() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(_load);
    if (ref.mounted) state = result;
  }

  Future<NoticesState> _load() async {
    final feed = await _repository.getNotices();
    return NoticesState(serverTime: feed.serverTime, notices: feed.notices);
  }

  /// Pull to refresh. The list stays on screen while it loads; if it fails, the old list stays
  /// and the failure is returned for a snackbar.
  Future<Failure?> refresh() async {
    if (!state.hasValue) {
      await retry();
      return null;
    }
    try {
      final feed = await _repository.getNotices();
      _update(
        (current) => current.copyWith(
          serverTime: feed.serverTime,
          notices: feed.notices,
        ),
      );
      return null;
    } on Failure catch (failure) {
      return failure;
    }
  }

  /// Marks [id] read on screen at once, then saves it.
  ///
  /// Ignored if it already reads as read, which covers a double tap: the first tap put the id in
  /// `pending`, so the second one sends nothing.
  Future<Failure?> markRead(String id) => _setRead(id, true);

  /// Marks [id] unread on screen at once, then saves it (swipe, or Undo after a swipe).
  Future<Failure?> markUnread(String id) => _setRead(id, false);

  Future<Failure?> _setRead(String id, bool read) async {
    final current = state.value;
    final notice = current?.notices.where((n) => n.id == id).firstOrNull;
    if (current == null || notice == null || current.isRead(notice) == read) {
      return null;
    }

    _update((s) => s.copyWith(pending: {...s.pending, id: read}));
    try {
      await (read ? _repository.markAsRead(id) : _repository.markAsUnread(id));
      _update(
        (s) => _dropPending(
          s.copyWith(
            notices: [
              for (final n in s.notices)
                n.id == id ? n.copyWith(isRead: read) : n,
            ],
          ),
          id,
          read,
        ),
      );
      return null;
    } on Failure catch (failure) {
      // Rollback: drop only this change; the notice shows what it was before.
      _update((s) => _dropPending(s, id, read));
      return failure;
    }
  }

  /// Removes the pending change for [id], unless a newer one (an Undo) has replaced it meanwhile:
  /// that one is still on its way and must keep showing.
  static NoticesState _dropPending(NoticesState s, String id, bool read) {
    if (s.pending[id] != read) return s;
    return s.copyWith(pending: {...s.pending}..remove(id));
  }

  /// Marks everything read on screen at once, then saves it. Ignored while it is already
  /// running or when nothing is unread.
  Future<Failure?> markAllRead() async {
    final current = state.value;
    if (current == null || current.savingAll || current.unreadCount == 0) {
      return null;
    }

    _update((s) => s.copyWith(savingAll: true));
    try {
      await _repository.markAllAsRead();
      _update(
        (s) => s.copyWith(
          savingAll: false,
          notices: _withRead(s.notices, (_) => true),
        ),
      );
      return null;
    } on Failure catch (failure) {
      _update((s) => s.copyWith(savingAll: false));
      return failure;
    }
  }

  /// Changes the current list, if there still is one (a save can finish after a reload
  /// started, or after the controller is gone).
  void _update(NoticesState Function(NoticesState current) change) {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null) return;
    state = AsyncData(change(current));
  }

  static List<Notice> _withRead(
    List<Notice> notices,
    bool Function(Notice notice) test,
  ) => [
    for (final notice in notices)
      test(notice) ? notice.copyWith(isRead: true) : notice,
  ];
}

/// The unread badge. Counts down the moment a card is opened, and back up on a rollback.
@riverpod
int unreadCount(Ref ref) {
  return ref.watch(noticesControllerProvider).value?.unreadCount ?? 0;
}
