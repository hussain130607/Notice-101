import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// JSON shape of one notice, exactly as the API sends it.
@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required String publishedAt,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    String? link,
  }) = _NoticeDto;

  const NoticeDto._();

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toEntity({required DateTime serverTime, bool? readOverride}) => Notice(
    id: id,
    category: NoticeCategory.parse(category),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: parsePublishedAt(publishedAt, serverTime),
    isRead: readOverride ?? isRead,
    link: link == null ? null : Uri.tryParse(link!),
  );
}

/// `{ server_time, notices: [...] }`
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    @JsonKey(name: 'server_time') required String serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);
}

/// Accepts a full ISO-8601 timestamp, or the time-only form used in the brief's
/// sample ("09:45:00"). A time-only value is placed on the server's date, or on
/// the day before if that would put it in the future.
DateTime parsePublishedAt(String raw, DateTime serverTime) {
  final full = DateTime.tryParse(raw);
  if (full != null) return full;

  final match = RegExp(
    r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$',
  ).firstMatch(raw.trim());
  if (match == null) {
    throw FormatException('Unrecognised published_at value', raw);
  }
  final local = serverTime.toLocal();
  var candidate = DateTime(
    local.year,
    local.month,
    local.day,
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
    int.parse(match.group(3) ?? '0'),
  );
  if (candidate.isAfter(local)) {
    candidate = candidate.subtract(const Duration(days: 1));
  }
  return candidate;
}
