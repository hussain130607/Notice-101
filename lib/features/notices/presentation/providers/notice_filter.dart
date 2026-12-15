import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notice_filter.freezed.dart';
part 'notice_filter.g.dart';

enum StatusFilter { all, unread }

/// Order of category chips (matches the wireframe: Exams, then Classes).
const List<NoticeCategory> kCategoryOrder = [
  NoticeCategory.exams,
  NoticeCategory.classes,
  NoticeCategory.general,
  NoticeCategory.events,
  NoticeCategory.other,
];

@freezed
abstract class NoticeFilter with _$NoticeFilter {
  const factory NoticeFilter({
    @Default(StatusFilter.all) StatusFilter status,
    NoticeCategory? category,
    @Default('') String query,

    /// Notices opened while the Unread filter was on. They stay in view until
    /// the filter changes, so a card doesn't vanish the moment you open it.
    @Default(<String>{}) Set<String> stickyIds,
  }) = _NoticeFilter;

  const NoticeFilter._();

  bool get isActive =>
      status != StatusFilter.all || category != null || query.trim().isNotEmpty;
}

@Riverpod(keepAlive: true)
class NoticeFilterController extends _$NoticeFilterController {
  @override
  NoticeFilter build() => const NoticeFilter();

  void setStatus(StatusFilter status) =>
      state = state.copyWith(status: status, stickyIds: const {});

  /// Tapping the selected category again clears it.
  void toggleCategory(NoticeCategory category) => state = state.copyWith(
    category: state.category == category ? null : category,
    stickyIds: const {},
  );

  void setQuery(String query) => state = state.copyWith(query: query);

  void keepVisible(String id) {
    if (state.status == StatusFilter.unread) {
      state = state.copyWith(stickyIds: {...state.stickyIds, id});
    }
  }

  void clear() => state = const NoticeFilter();
}

/// The notice whose full text is shown (one at a time, like an accordion).
@Riverpod(keepAlive: true)
class ExpandedNotice extends _$ExpandedNotice {
  @override
  String? build() => null;

  void toggle(String id) => state = state == id ? null : id;
  void open(String id) => state = id;
  void close() => state = null;
}

/// Pure filtering, kept out of widgets so it can be unit tested.
List<Notice> applyNoticeFilter(List<Notice> notices, NoticeFilter filter) {
  return notices.where((n) {
    if (filter.status == StatusFilter.unread &&
        n.isRead &&
        !filter.stickyIds.contains(n.id)) {
      return false;
    }
    if (filter.category != null && n.category != filter.category) return false;
    return n.matches(filter.query);
  }).toList();
}

/// Categories that actually appear in the data, in chip order.
List<NoticeCategory> availableCategories(List<Notice> notices) {
  final present = notices.map((n) => n.category).toSet();
  return kCategoryOrder.where(present.contains).toList();
}
