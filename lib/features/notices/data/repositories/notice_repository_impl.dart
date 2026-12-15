import 'package:dio/dio.dart';

import '../../domain/entities/notice.dart';
import '../../domain/failures/notice_failure.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_local_data_source.dart';
import '../datasources/notice_remote_data_source.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required NoticeRemoteDataSource remote,
    required NoticeLocalDataSource local,
    Future<void> Function()? onReset,
  }) : _remote = remote,
       _local = local,
       _onReset = onReset;

  final NoticeRemoteDataSource _remote;
  final NoticeLocalDataSource _local;
  final Future<void> Function()? _onReset;

  /// Ids seen in the last full fetch, used to persist "mark all read".
  final Set<String> _knownIds = {};

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) =>
      _guard(() async {
        final dto = await _remote.getNotices(unreadOnly: unreadOnly);
        final serverTime = DateTime.tryParse(dto.serverTime) ?? DateTime.now();
        final saved = _local.readFlags();
        final notices =
            dto.notices
                .map(
                  (n) => n.toEntity(
                    serverTime: serverTime,
                    readOverride: saved[n.id],
                  ),
                )
                .where((n) => !unreadOnly || !n.isRead)
                .toList()
              ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
        if (!unreadOnly) {
          _knownIds
            ..clear()
            ..addAll(notices.map((n) => n.id));
        }
        return NoticeFeed(serverTime: serverTime, notices: notices);
      });

  @override
  Future<void> markRead(String id) => _guard(() async {
    await _remote.markRead(id);
    await _local.setRead(id, isRead: true);
  });

  @override
  Future<void> markUnread(String id) => _guard(() async {
    await _remote.markUnread(id);
    await _local.setRead(id, isRead: false);
  });

  @override
  Future<int> markAllRead() => _guard(() async {
    final updated = await _remote.markAllRead();
    await _local.setMany({for (final id in _knownIds) id: true});
    return updated;
  });

  @override
  Future<void> resetDemoData() async {
    await _local.clear();
    await _onReset?.call();
  }

  /// Converts transport errors into domain failures.
  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const NetworkFailure(),
        DioExceptionType.badResponse => ServerFailure(e.response?.statusCode),
        _ =>
          e.error is NoticeFailure
              ? e.error! as NoticeFailure
              : const NetworkFailure(),
      };
    } on NoticeFailure {
      rethrow;
    } on Object catch (e) {
      throw UnexpectedFailure(e);
    }
  }
}
