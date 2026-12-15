import 'dart:async';

import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

Notice makeNotice(
  String id, {
  bool isRead = false,
  NoticeCategory category = NoticeCategory.general,
  DateTime? publishedAt,
  String? link,
}) => Notice(
  id: id,
  category: category,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: publishedAt ?? DateTime(2026, 12, 16, 10),
  isRead: isRead,
  link: link == null ? null : Uri.parse(link),
);

/// A repository whose saves can be held open (to test optimistic UI and the
/// double-tap guard) or made to fail (to test rollback).
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.notices);

  List<Notice> notices;
  NoticeFailure? nextFetchError;
  NoticeFailure? nextSaveError;

  /// When set, saves wait for this completer before finishing.
  Completer<void>? gate;

  int fetchCalls = 0;
  final List<String> saveCalls = [];

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) async {
    fetchCalls++;
    final error = nextFetchError;
    nextFetchError = null;
    if (error != null) throw error;
    return NoticeFeed(
      serverTime: DateTime(2026, 12, 16, 12),
      notices: [
        for (final n in notices)
          if (!unreadOnly || !n.isRead) n,
      ],
    );
  }

  Future<void> _save(String call, void Function() apply) async {
    saveCalls.add(call);
    if (gate != null) await gate!.future;
    final error = nextSaveError;
    nextSaveError = null;
    if (error != null) throw error;
    apply();
  }

  void _set(Set<String> ids, bool isRead) => notices = [
    for (final n in notices)
      ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
  ];

  @override
  Future<void> markRead(String id) => _save('read:$id', () => _set({id}, true));

  @override
  Future<void> markUnread(String id) =>
      _save('unread:$id', () => _set({id}, false));

  @override
  Future<int> markAllRead() async {
    final count = notices.where((n) => !n.isRead).length;
    await _save('read-all', () => _set(notices.map((n) => n.id).toSet(), true));
    return count;
  }

  @override
  Future<void> resetDemoData() async {}
}
