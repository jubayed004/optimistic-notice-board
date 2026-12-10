import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice_feed.dart';
import '../../domain/failures/failure.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_local_data_source.dart';
import '../datasources/notice_remote_data_source.dart';

part 'notice_repository_impl.g.dart';

/// [NoticeRepository] over the (mock) API plus the phone's storage.
///
/// - A notice is read if the server says so **or** the phone remembers reading it, unless the
///   phone remembers marking it unread. After a restart the mock server forgets, the phone does
///   not.
/// - The phone saves a read only after the server said yes, so a failed save leaves nothing
///   behind to roll back.
/// - Every error leaves here as a [Failure].
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({required this._remote, required this._local});

  final NoticeRemoteDataSource _remote;
  final NoticeLocalDataSource _local;

  /// The ids from the last load: "mark all read" saves these on the phone, because the server
  /// answers only with a count.
  Set<String> _loadedIds = {};

  @override
  Future<NoticeFeed> getNotices() => _guard(() async {
    final response = await _remote.getNotices();
    final readOnPhone = _local.readIds();
    final unreadOnPhone = _local.unreadIds();
    _loadedIds = {for (final dto in response.notices) dto.id};

    return NoticeFeed(
      serverTime: response.serverTime,
      notices: [
        for (final dto in response.notices)
          dto.toEntity(
            isRead:
                (dto.isRead || readOnPhone.contains(dto.id)) &&
                !unreadOnPhone.contains(dto.id),
          ),
      ],
    );
  });

  @override
  Future<void> markAsRead(String id) => _guard(() async {
    await _remote.markAsRead(id);
    await _local.saveRead([id]);
  });

  @override
  Future<void> markAsUnread(String id) => _guard(() async {
    await _remote.markAsUnread(id);
    await _local.saveUnread([id]);
  });

  @override
  Future<int> markAllAsRead() => _guard(() async {
    final updated = await _remote.markAllAsRead();
    await _local.saveRead(_loadedIds);
    return updated;
  });

  /// Runs [call] and turns whatever it throws into a [Failure].
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw _fromDio(e);
    } on Object {
      // A body we could not read (bad JSON, a missing field) or a storage error.
      throw Failure.unknown;
    }
  }

  static Failure _fromDio(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => Failure.network,
      DioExceptionType.badResponse => Failure.server,
      _ => Failure.unknown,
    };
  }
}

@Riverpod(keepAlive: true)
NoticeRepositoryImpl noticeRepositoryImpl(Ref ref) {
  return NoticeRepositoryImpl(
    remote: ref.watch(noticeRemoteDataSourceProvider),
    local: ref.watch(noticeLocalDataSourceProvider),
  );
}
