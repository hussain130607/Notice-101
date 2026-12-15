import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/clock.dart';
import '../../domain/entities/notice.dart';
import '../../domain/failures/notice_failure.dart';
import '../../domain/repositories/notice_repository.dart';

part 'notices_controller.freezed.dart';
part 'notices_controller.g.dart';

/// Outcome of a user action, so the screen knows whether to show a snackbar.
enum ActionResult {
  /// Saved on the server.
  done,

  /// Ignored: already in that state, or a request for it is still running
  /// (this is the double-tap guard).
  skipped,

  /// The save failed and the change was rolled back.
  failed,
}

@freezed
abstract class NoticesState with _$NoticesState {
  const factory NoticesState({
    required List<Notice> notices,
    required DateTime serverTime,
    required DateTime fetchedAt,

    /// Notices whose read/unread save is still running.
    @Default(<String>{}) Set<String> pendingIds,

    /// "Mark all read" is running.
    @Default(false) bool markingAll,
  }) = _NoticesState;

  const NoticesState._();

  int get unreadCount => notices.where((n) => !n.isRead).length;
  int get readCount => notices.length - unreadCount;

  /// Server-aligned "now", so relative times use the server's clock.
  DateTime nowFrom(DateTime clientNow) =>
      serverTime.add(clientNow.difference(fetchedAt));
}

/// Owns the notice list and every change to it.
///
/// Read changes are optimistic: the UI updates at once, the save runs in the
/// background, and on failure the notice goes back to how it was.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  /// Optimistic values of saves that are still running (id → isRead). Used for
  /// the double-tap guard and re-applied if a refresh lands mid-save.
  final Map<String, bool> _inFlight = {};

  NoticeRepository get _repo => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticesState> build() => _fetch(ref.watch(noticeRepositoryProvider));

  Future<NoticesState> _fetch(NoticeRepository repo) async {
    final feed = await repo.fetchNotices();
    final notices = feed.notices
        .map(
          (n) => _inFlight.containsKey(n.id)
              ? n.copyWith(isRead: _inFlight[n.id]!)
              : n,
        )
        .toList();
    return NoticesState(
      notices: notices,
      serverTime: feed.serverTime,
      fetchedAt: ref.read(clockProvider)(),
    );
  }

  /// Retry from the full-screen error: show skeletons again, then fetch.
  Future<void> retry() async {
    state = const AsyncLoading<NoticesState>();
    state = await AsyncValue.guard(() => _fetch(_repo));
  }

  /// Pull to refresh. Keeps the current list on failure and returns false so
  /// the screen can say so; with no list yet, falls back to the error state.
  Future<bool> refresh() async {
    final previous = state.value;
    try {
      final next = await _fetch(_repo);
      if (!ref.mounted) return true;
      final latest = state.value;
      state = AsyncData(
        next.copyWith(
          pendingIds: latest?.pendingIds ?? const {},
          markingAll: latest?.markingAll ?? false,
        ),
      );
      return true;
    } on NoticeFailure catch (e, st) {
      if (ref.mounted && previous == null) state = AsyncError(e, st);
      return false;
    }
  }

  Future<ActionResult> markRead(String id) => _setRead(id, isRead: true);

  Future<ActionResult> markUnread(String id) => _setRead(id, isRead: false);

  Future<ActionResult> _setRead(String id, {required bool isRead}) async {
    final current = state.value;
    if (current == null || current.markingAll || _inFlight.containsKey(id)) {
      return ActionResult.skipped;
    }
    final index = current.notices.indexWhere((n) => n.id == id);
    if (index == -1 || current.notices[index].isRead == isRead) {
      return ActionResult.skipped;
    }

    _inFlight[id] = isRead;
    _update(
      (s) => s.copyWith(
        notices: _withRead(s.notices, {id}, isRead),
        pendingIds: {...s.pendingIds, id},
      ),
    );

    try {
      await (isRead ? _repo.markRead(id) : _repo.markUnread(id));
      _inFlight.remove(id);
      _update((s) => s.copyWith(pendingIds: {...s.pendingIds}..remove(id)));
      return ActionResult.done;
    } on NoticeFailure {
      _inFlight.remove(id);
      _update(
        (s) => s.copyWith(
          notices: _withRead(s.notices, {id}, !isRead),
          pendingIds: {...s.pendingIds}..remove(id),
        ),
      );
      return ActionResult.failed;
    }
  }

  Future<ActionResult> markAllRead() async {
    final current = state.value;
    if (current == null || current.markingAll) return ActionResult.skipped;
    final ids = current.notices
        .where((n) => !n.isRead && !_inFlight.containsKey(n.id))
        .map((n) => n.id)
        .toSet();
    if (ids.isEmpty) return ActionResult.skipped;

    for (final id in ids) {
      _inFlight[id] = true;
    }
    _update(
      (s) => s.copyWith(
        notices: _withRead(s.notices, ids, true),
        markingAll: true,
      ),
    );

    try {
      await _repo.markAllRead();
      ids.forEach(_inFlight.remove);
      _update((s) => s.copyWith(markingAll: false));
      return ActionResult.done;
    } on NoticeFailure {
      ids.forEach(_inFlight.remove);
      _update(
        (s) => s.copyWith(
          notices: _withRead(s.notices, ids, false),
          markingAll: false,
        ),
      );
      return ActionResult.failed;
    }
  }

  /// Demo controls: forget saved read flags and reload the mock data.
  Future<void> resetDemoData() async {
    _inFlight.clear();
    await _repo.resetDemoData();
    await retry();
  }

  void _update(NoticesState Function(NoticesState) change) {
    final s = state.value;
    if (s == null || !ref.mounted) return;
    state = AsyncData(change(s));
  }

  static List<Notice> _withRead(
    List<Notice> notices,
    Set<String> ids,
    bool isRead,
  ) => [
    for (final n in notices)
      ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
  ];
}
