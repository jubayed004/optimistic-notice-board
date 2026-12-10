import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import '../../domain/failures/failure.dart';
import 'notices_controller.dart';

part 'notices_view_controller.freezed.dart';
part 'notices_view_controller.g.dart';

/// The chips above the list: everything, only unread, or one category.
enum NoticeFilter {
  all,
  unread,
  exams(NoticeCategory.exams),
  classes(NoticeCategory.classes),
  general(NoticeCategory.general);

  const NoticeFilter([this.category]);

  /// The category this chip shows, or null for All and Unread.
  final NoticeCategory? category;
}

/// What the screen shows of the list: which chip is on, which card is open.
@freezed
abstract class NoticesViewState with _$NoticesViewState {
  const factory NoticesViewState({
    @Default(NoticeFilter.all) NoticeFilter filter,

    /// The open card. One at a time.
    String? expandedId,

    /// Cards opened while the Unread chip is on. They are read now, but stay in the Unread
    /// list until the chip changes or the list reloads, so a card never vanishes from under the
    /// finger that opened it.
    @Default(<String>{}) Set<String> keptIds,
  }) = _NoticesViewState;
}

/// The screen's own state, and the actions that touch it as well as the notices.
@riverpod
class NoticesViewController extends _$NoticesViewController {
  NoticesController get _notices =>
      ref.read(noticesControllerProvider.notifier);

  @override
  NoticesViewState build() => const NoticesViewState();

  void selectFilter(NoticeFilter filter) {
    state = state.copyWith(filter: filter, keptIds: {});
  }

  /// Opens the card [id] (closing any other) and marks it read; tapping the open card closes
  /// it. Returns the failure if the save did not go through.
  Future<Failure?> toggle(String id) async {
    if (state.expandedId == id) {
      state = state.copyWith(expandedId: null);
      return null;
    }
    state = state.copyWith(
      expandedId: id,
      keptIds: state.filter == NoticeFilter.unread
          ? {...state.keptIds, id}
          : state.keptIds,
    );
    return _notices.markRead(id);
  }

  /// "Mark all read". The Unread list empties out ("You're all caught up").
  Future<Failure?> markAllRead() {
    state = state.copyWith(keptIds: {});
    return _notices.markAllRead();
  }

  /// Pull to refresh.
  Future<Failure?> refresh() {
    state = state.copyWith(keptIds: {});
    return _notices.refresh();
  }
}

/// The cards to show for the chip that is on.
@riverpod
List<Notice> visibleNotices(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value?.shown ?? const [];
  final view = ref.watch(noticesViewControllerProvider);

  return switch (view.filter) {
    NoticeFilter.all => notices,
    NoticeFilter.unread => [
      for (final notice in notices)
        if (!notice.isRead || view.keptIds.contains(notice.id)) notice,
    ],
    NoticeFilter.exams || NoticeFilter.classes || NoticeFilter.general => [
      for (final notice in notices)
        if (notice.category == view.filter.category) notice,
    ],
  };
}
