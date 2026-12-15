/// A relative time bucket, kept free of any UI or l10n so it can be unit tested.
sealed class RelativeTime {
  const RelativeTime();

  /// Picks the bucket for [published] as seen at [now] (both in local time).
  factory RelativeTime.between(DateTime published, DateTime now) {
    final p = published.toLocal();
    final n = now.toLocal();
    final diff = n.difference(p);

    if (diff.inMinutes < 1) return const JustNow();
    if (diff.inMinutes < 60) return MinutesAgo(diff.inMinutes);

    final dayGap = DateTime(
      n.year,
      n.month,
      n.day,
    ).difference(DateTime(p.year, p.month, p.day)).inDays;

    // Same calendar day, or only a few hours across midnight: "3 h ago".
    if (dayGap == 0 || diff.inHours < 6) return HoursAgo(diff.inHours);
    if (dayGap == 1) return const Yesterday();
    if (dayGap < 7) return Weekday(p);
    return CalendarDate(p);
  }
}

class JustNow extends RelativeTime {
  const JustNow();
}

class MinutesAgo extends RelativeTime {
  const MinutesAgo(this.minutes);
  final int minutes;
}

class HoursAgo extends RelativeTime {
  const HoursAgo(this.hours);
  final int hours;
}

class Yesterday extends RelativeTime {
  const Yesterday();
}

class Weekday extends RelativeTime {
  const Weekday(this.date);
  final DateTime date;
}

class CalendarDate extends RelativeTime {
  const CalendarDate(this.date);
  final DateTime date;
}
