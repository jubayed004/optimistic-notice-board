import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notices_state.freezed.dart';

/// The notice list on screen, in two layers:
///
/// - [notices]: what the server has confirmed.
/// - [savingIds] / [savingAll]: reads the user has made that the server has not answered yet.
///   They show as read straight away (optimistic).
///
/// When a save succeeds, its read moves into [notices]. When it fails, it is simply dropped, so
/// exactly that change is undone and nothing else: a read confirmed meanwhile stays read.
@freezed
abstract class NoticesState with _$NoticesState {
  const factory NoticesState({
    required DateTime serverTime,
    required List<Notice> notices,
    @Default(<String>{}) Set<String> savingIds,
    @Default(false) bool savingAll,
  }) = _NoticesState;

  const NoticesState._();

  /// Read as the user sees it: confirmed, or a save for it is on the way.
  bool isRead(Notice notice) =>
      notice.isRead || savingAll || savingIds.contains(notice.id);

  /// The list as it should look on screen.
  List<Notice> get shown => [
    for (final notice in notices)
      notice.isRead || !isRead(notice) ? notice : notice.copyWith(isRead: true),
  ];

  int get unreadCount => notices.where((notice) => !isRead(notice)).length;
}
