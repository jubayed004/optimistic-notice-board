import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notices_state.freezed.dart';

/// The notice list on screen, in two layers:
///
/// - [notices]: what the server has confirmed.
/// - [pending] / [savingAll]: changes the user has made that the server has not answered yet.
///   They show straight away (optimistic). [pending] maps an id to where it is going: `true`
///   read (tap or swipe), `false` unread (swipe or Undo).
///
/// When a save succeeds, its change moves into [notices]. When it fails, it is simply dropped,
/// so exactly that change is undone and nothing else: a read confirmed meanwhile stays read.
@freezed
abstract class NoticesState with _$NoticesState {
  const factory NoticesState({
    required DateTime serverTime,
    required List<Notice> notices,
    @Default(<String, bool>{}) Map<String, bool> pending,
    @Default(false) bool savingAll,
  }) = _NoticesState;

  const NoticesState._();

  /// Read as the user sees it: the newest pending change for it, else "mark all" if it is
  /// running, else what the server confirmed.
  bool isRead(Notice notice) =>
      pending[notice.id] ?? (savingAll || notice.isRead);

  /// The list as it should look on screen.
  List<Notice> get shown => [
    for (final notice in notices)
      isRead(notice) == notice.isRead
          ? notice
          : notice.copyWith(isRead: isRead(notice)),
  ];

  int get unreadCount => notices.where((notice) => !isRead(notice)).length;
}
