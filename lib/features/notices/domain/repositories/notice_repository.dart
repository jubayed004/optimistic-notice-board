import '../entities/notice_feed.dart';
import '../failures/failure.dart';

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

  /// Marks every notice read. Returns how many changed.
  Future<int> markAllAsRead();
}
