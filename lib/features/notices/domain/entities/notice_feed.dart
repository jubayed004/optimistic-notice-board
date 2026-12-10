import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice.dart';

part 'notice_feed.freezed.dart';

/// What one load of the notice list returns.
///
/// [serverTime] comes with the list so "2 h ago" is measured against the server's clock, not
/// the phone's (which may be wrong).
@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const factory NoticeFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticeFeed;
}
