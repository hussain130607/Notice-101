import 'package:dio/dio.dart';

import '../dto/notice_dto.dart';

/// Thin wrapper over the four notice endpoints.
class NoticeRemoteDataSource {
  NoticeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> getNotices({bool unreadOnly = false}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(res.data!);
  }

  Future<void> markRead(String id) => _dio.post<void>('/notices/$id/read');

  Future<void> markUnread(String id) => _dio.post<void>('/notices/$id/unread');

  Future<int> markAllRead() async {
    final res = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return (res.data?['updated'] as num?)?.toInt() ?? 0;
  }
}
