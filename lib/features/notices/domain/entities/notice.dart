import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory {
  classes,
  exams,
  general,
  events,
  other;

  static NoticeCategory parse(String raw) => NoticeCategory.values.firstWhere(
    (c) => c.name == raw.trim().toLowerCase(),
    orElse: () => NoticeCategory.other,
  );
}

/// A notice as the app understands it, independent of the API's JSON shape.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    Uri? link,
  }) = _Notice;

  const Notice._();

  String title(String languageCode) => languageCode == 'bn' ? titleBn : titleEn;
  String body(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;

  /// Case-insensitive match against both languages, so a Bangla reader can
  /// still find a notice by an English word and vice versa.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return titleEn.toLowerCase().contains(q) ||
        bodyEn.toLowerCase().contains(q) ||
        titleBn.contains(q) ||
        bodyBn.contains(q);
  }
}

/// One answer from `GET /notices`.
@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const factory NoticeFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticeFeed;
}
