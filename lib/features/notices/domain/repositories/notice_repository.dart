import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../entities/notice_feed.dart';
import '../failures/failure.dart';

part 'notice_repository.g.dart';

/// Where notices come from and where read flags are saved.
///
/// The controller only knows this contract; the data layer supplies the real class
/// (`NoticeRepositoryImpl`, mock API + local storage). Tests can pass a fake.
///
/// Every method throws a [Failure], never anything else.
abstract interface class NoticeRepository {
  /// Loads all notices. Ones already read on this phone come back with `isRead: true`, even
  /// after an app restart.
  Future<NoticeFeed> getNotices();

  /// Marks the notice [id] read on the server and remembers it on the phone.
  Future<void> markAsRead(String id);

  /// Marks the notice [id] unread again (swipe), on the server and on the phone.
  Future<void> markAsUnread(String id);

  /// Marks every notice read. Returns how many changed.
  Future<int> markAllAsRead();
}

/// The repository the controller reads. Declared here, in the domain, so presentation never has to
/// import the data layer; `main.dart` points it at the data layer's class with an override.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError(
    'Pointed at NoticeRepositoryImpl in app_overrides.dart.',
  );
}
