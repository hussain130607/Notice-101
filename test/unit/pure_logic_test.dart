import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/utils/localized_digits.dart';
import 'package:notice_101/core/utils/relative_time.dart';
import 'package:notice_101/features/notices/data/dto/notice_dto.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_filter.dart';

import '../helpers/fake_repository.dart';

void main() {
  group('RelativeTime', () {
    final now = DateTime(2026, 12, 16, 12); // a Wednesday

    test('buckets', () {
      expect(
        RelativeTime.between(now.subtract(const Duration(seconds: 20)), now),
        isA<JustNow>(),
      );
      expect(
        (RelativeTime.between(now.subtract(const Duration(minutes: 5)), now)
                as MinutesAgo)
            .minutes,
        5,
      );
      expect(
        (RelativeTime.between(DateTime(2026, 12, 16, 10), now) as HoursAgo)
            .hours,
        2,
      );
      expect(
        RelativeTime.between(DateTime(2026, 12, 15, 9), now),
        isA<Yesterday>(),
      );
      expect(
        RelativeTime.between(DateTime(2026, 12, 14, 9), now),
        isA<Weekday>(),
      );
      expect(
        RelativeTime.between(DateTime(2026, 12, 1), now),
        isA<CalendarDate>(),
      );
    });

    test('a few hours across midnight reads as hours, not "Yesterday"', () {
      final justAfterMidnight = DateTime(2026, 12, 16, 1);
      expect(
        RelativeTime.between(DateTime(2026, 12, 15, 23), justAfterMidnight),
        isA<HoursAgo>(),
      );
    });
  });

  group('localizeDigits', () {
    test('converts to Bangla digits only for bn', () {
      expect(localizeDigits(1207, 'bn'), '১২০৭');
      expect(localizeDigits('3 of 12', 'bn'), '৩ of ১২');
      expect(localizeDigits(1207, 'en'), '1207');
    });
  });

  group('NoticeDto', () {
    final server = DateTime(2026, 12, 16, 12);

    test('parses the snake_case JSON from the brief', () {
      final dto = NoticeDto.fromJson({
        'id': 'n_001',
        'category': 'classes',
        'title_en': 'Class rescheduled',
        'title_bn': 'ক্লাসের সময় পরিবর্তন',
        'body_en': 'b',
        'body_bn': 'ব',
        'published_at': '09:45:00',
        'is_read': false,
      });
      final n = dto.toEntity(serverTime: server);
      expect(n.category, NoticeCategory.classes);
      expect(n.publishedAt, DateTime(2026, 12, 16, 9, 45));
      expect(n.title('bn'), 'ক্লাসের সময় পরিবর্তন');
      expect(n.link, isNull);
    });

    test(
      'time-only values later than server time belong to the day before',
      () {
        expect(
          parsePublishedAt('16:00:01', server),
          DateTime(2026, 12, 15, 16, 0, 1),
        );
      },
    );

    test('ISO timestamps are used as-is; bad values throw', () {
      expect(
        parsePublishedAt('2026-12-14T11:59:59Z', server),
        DateTime.utc(2026, 12, 14, 11, 59, 59),
      );
      expect(() => parsePublishedAt('soon', server), throwsFormatException);
    });

    test('unknown categories fall back to "other"; local flag overrides', () {
      final dto = NoticeDto.fromJson({
        'id': 'x',
        'category': 'sports',
        'title_en': 't',
        'title_bn': 't',
        'body_en': 'b',
        'body_bn': 'b',
        'published_at': '2026-12-16T10:00:00Z',
        'is_read': false,
      });
      final n = dto.toEntity(serverTime: server, readOverride: true);
      expect(n.category, NoticeCategory.other);
      expect(n.isRead, isTrue);
    });
  });

  group('applyNoticeFilter', () {
    final notices = [
      makeNotice('a', category: NoticeCategory.exams),
      makeNotice('b', isRead: true, category: NoticeCategory.exams),
      makeNotice('c', category: NoticeCategory.classes),
    ];

    test('status, category and search combine', () {
      expect(applyNoticeFilter(notices, const NoticeFilter()), hasLength(3));
      expect(
        applyNoticeFilter(
          notices,
          const NoticeFilter(status: StatusFilter.unread),
        ).map((n) => n.id),
        ['a', 'c'],
      );
      expect(
        applyNoticeFilter(
          notices,
          const NoticeFilter(category: NoticeCategory.exams),
        ).map((n) => n.id),
        ['a', 'b'],
      );
      expect(
        applyNoticeFilter(
          notices,
          const NoticeFilter(query: 'title c'),
        ).map((n) => n.id),
        ['c'],
      );
      expect(
        applyNoticeFilter(
          notices,
          const NoticeFilter(query: 'বিবরণ b'),
        ).map((n) => n.id),
        ['b'],
      );
    });

    test('a notice opened under the Unread filter stays visible', () {
      final read = [makeNotice('a', isRead: true)];
      const filter = NoticeFilter(
        status: StatusFilter.unread,
        stickyIds: {'a'},
      );
      expect(applyNoticeFilter(read, filter), hasLength(1));
    });

    test('category chips follow the wireframe order and skip missing ones', () {
      expect(availableCategories(notices), [
        NoticeCategory.exams,
        NoticeCategory.classes,
      ]);
    });
  });
}
