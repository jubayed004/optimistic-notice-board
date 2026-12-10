import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/dio_provider.dart';
import '../dtos/notice_list_response_dto.dart';

part 'notice_remote_data_source.g.dart';

/// Talks to the notice API. Only HTTP and JSON here: errors go up as they are (DioException),
/// and the repository decides what they mean.
class NoticeRemoteDataSource {
  NoticeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<NoticeListResponseDto> getNotices() async {
    final response = await _dio.get<Map<String, dynamic>>('/notices');
    return NoticeListResponseDto.fromJson(response.data!);
  }

  Future<void> markAsRead(String id) async {
    await _dio.post<void>('/notices/$id/read');
  }

  Future<void> markAsUnread(String id) async {
    await _dio.post<void>('/notices/$id/unread');
  }

  /// Returns how many notices the server changed.
  Future<int> markAllAsRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return response.data!['updated'] as int;
  }
}

@Riverpod(keepAlive: true)
NoticeRemoteDataSource noticeRemoteDataSource(Ref ref) {
  return NoticeRemoteDataSource(ref.watch(dioProvider));
}
