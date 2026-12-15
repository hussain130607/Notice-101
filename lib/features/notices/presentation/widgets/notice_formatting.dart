import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/localized_digits.dart';
import '../../../../core/utils/relative_time.dart';
import '../../domain/entities/notice.dart';

extension NoticeCategoryUi on NoticeCategory {
  String get label => 'category.$name'.tr();

  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.campaign_rounded,
    NoticeCategory.classes => Icons.videocam_rounded,
    NoticeCategory.general => Icons.description_rounded,
    NoticeCategory.events => Icons.event_available_rounded,
    NoticeCategory.other => Icons.notifications_rounded,
  };
}

/// "2 h ago", "Yesterday", "Mon", "7 Dec" — or the Bangla equivalents.
String formatRelativeTime(DateTime published, DateTime now, String lang) {
  final bucket = RelativeTime.between(published, now);
  final text = switch (bucket) {
    JustNow() => 'time.justNow'.tr(),
    MinutesAgo(:final minutes) => 'time.minutesAgo'.tr(args: ['$minutes']),
    HoursAgo(:final hours) => 'time.hoursAgo'.tr(args: ['$hours']),
    Yesterday() => 'time.yesterday'.tr(),
    Weekday(:final date) => DateFormat.E(lang).format(date),
    CalendarDate(:final date) => DateFormat.MMMd(lang).format(date),
  };
  return localizeDigits(text, lang);
}
