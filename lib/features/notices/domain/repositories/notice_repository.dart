import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../entities/notice.dart';

part 'notice_repository.g.dart';

/// The only door between the notice screens and wherever notices come from.
/// All methods throw a `NoticeFailure` on error.
abstract interface class NoticeRepository {
  /// `GET /notices` (or `?filter=unread` when [unreadOnly]).
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false});

  /// `POST /notices/{id}/read`
  Future<void> markRead(String id);

  /// `POST /notices/{id}/unread` (extra endpoint for swipe-to-unread)
  Future<void> markUnread(String id);

  /// `POST /notices/read-all`, returns how many notices changed.
  Future<int> markAllRead();

  /// Clears stored read flags and restores the mock data (Demo controls).
  Future<void> resetDemoData();
}

/// Bound to the real implementation in `bootstrap.dart` and to fakes in tests,
/// so presentation code depends on this interface only, never on the data layer.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) =>
    throw UnimplementedError('noticeRepositoryProvider must be overridden');
