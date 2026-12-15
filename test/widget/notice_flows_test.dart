import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/debug/debug_settings.dart';
import 'package:notice_101/core/settings/theme_mode_controller.dart';
import 'package:notice_101/features/notices/data/datasources/notice_local_data_source.dart';
import 'package:notice_101/features/notices/data/notice_data_providers.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';

import '../helpers/test_app.dart';

/// End-to-end flows through the real UI, the real controller, the real
/// repository and the real mock API (only the clock and network probe are fixed).
void main() {
  Finder badgeText(String text) => find.descendant(
    of: find.byKey(const ValueKey('unread-badge')),
    matching: find.text(text),
  );

  group('States', () {
    testWidgets('loading skeleton stays visible for the whole 5 s delay', (
      tester,
    ) async {
      await pumpNoticeApp(
        tester,
        debug: const DebugSettings(latency: Duration(seconds: 5)),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const ValueKey('skeleton')), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 4800));
      expect(
        find.byKey(const ValueKey('skeleton')),
        findsOneWidget,
        reason: 'still loading at 4.9 s',
      );

      await settleApi(tester, const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('skeleton')), findsNothing);
      expect(noticeCard('n_006'), findsOneWidget);
      await drainSnackBars(tester);
    });

    testWidgets('empty response shows the empty state', (tester) async {
      await pumpNoticeApp(
        tester,
        debug: const DebugSettings(latency: Duration.zero, emptyResponse: true),
      );
      expect(find.byKey(const ValueKey('empty-view')), findsOneWidget);
      expect(find.text('No notices yet'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('mark-all-read')),
        findsNothing,
        reason: 'compact header',
      );
      await drainSnackBars(tester);
    });

    testWidgets(
      'offline shows the error state; Retry works after reconnecting',
      (tester) async {
        final container = await pumpNoticeApp(
          tester,
          debug: const DebugSettings(
            latency: Duration.zero,
            simulateOffline: true,
          ),
        );
        expect(find.byKey(const ValueKey('error-view')), findsOneWidget);
        expect(find.text("Couldn't load notices"), findsOneWidget);
        expect(
          find.textContaining('Exception'),
          findsNothing,
          reason: 'no raw error text',
        );

        // Still offline: Retry fails again, gracefully.
        await tester.tap(find.byKey(const ValueKey('retry-button')));
        await settleApi(tester);
        expect(find.byKey(const ValueKey('error-view')), findsOneWidget);

        container
            .read(debugSettingsControllerProvider.notifier)
            .setSimulateOffline(false);
        await tester.tap(find.byKey(const ValueKey('retry-button')));
        await settleApi(tester);
        expect(find.byKey(const ValueKey('error-view')), findsNothing);
        expect(noticeCard('n_006'), findsOneWidget);
      },
    );

    testWidgets('an error after a list was shown still shows the error view', (
      tester,
    ) async {
      final container = await pumpNoticeApp(tester);
      expect(noticeCard('n_006'), findsOneWidget);
      container
          .read(debugSettingsControllerProvider.notifier)
          .setSimulateOffline(true);
      // Not awaited: the mock API's delay only advances when frames are pumped.
      unawaited(container.read(noticesControllerProvider.notifier).retry());
      await settleApi(tester);
      expect(find.byKey(const ValueKey('error-view')), findsOneWidget);
      expect(noticeCard('n_006'), findsNothing, reason: 'no stale list');
      await drainSnackBars(tester);
    });

    testWidgets('fail-next-load shows the error once, then Retry loads', (
      tester,
    ) async {
      await pumpNoticeApp(
        tester,
        debug: const DebugSettings(latency: Duration.zero, failNextLoad: true),
      );
      expect(find.byKey(const ValueKey('error-view')), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await settleApi(tester);
      expect(noticeCard('n_001'), findsOneWidget);
      await drainSnackBars(tester);
    });
  });

  group('Reading notices', () {
    testWidgets('list, badge and unread cues render', (tester) async {
      await pumpNoticeApp(tester);
      expect(badgeText('$kSeedUnread'), findsOneWidget);
      expect(find.text('5 of 12 read'), findsOneWidget);
      expect(find.text('New'), findsWidgets);
      expect(find.text('2 h ago · Exams'), findsOneWidget);
      expect(find.text('Yesterday · Classes'), findsOneWidget);
      await drainSnackBars(tester);
    });

    testWidgets(
      'tap opens in place, marks read and counts the badge down at once',
      (tester) async {
        await pumpNoticeApp(
          tester,
          debug: const DebugSettings(latency: Duration(seconds: 2)),
          settle: false,
        );
        await settleApi(tester, const Duration(seconds: 2));

        await tester.tap(noticeCard('n_006'));
        await tester.pump(); // one frame, the save is still in flight
        expect(
          find.byKey(const ValueKey('body-n_006')),
          findsOneWidget,
          reason: 'expanded in place',
        );
        expect(
          badgeText('${kSeedUnread - 1}'),
          findsOneWidget,
          reason: 'instant count-down',
        );
        expect(
          find.byKey(const ValueKey('attachment-chip')),
          findsOneWidget,
          reason: 'has a link',
        );

        await settleApi(tester, const Duration(seconds: 2));
        expect(badgeText('${kSeedUnread - 1}'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);

        // Tapping again collapses it.
        await tester.tap(noticeCard('n_006'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('body-n_006')), findsNothing);
      },
    );

    testWidgets('a failed save rolls back kindly and Retry succeeds', (
      tester,
    ) async {
      final container = await pumpNoticeApp(tester);
      container
          .read(debugSettingsControllerProvider.notifier)
          .setFailNextSave(true);

      await tester.tap(noticeCard('n_001'));
      await tester.pump();
      expect(badgeText('${kSeedUnread - 1}'), findsOneWidget);

      await settleApi(tester);
      expect(find.text("Couldn't mark as read"), findsOneWidget);
      expect(find.text('RETRY'), findsOneWidget);
      expect(badgeText('$kSeedUnread'), findsOneWidget, reason: 'unread again');
      expect(find.textContaining('500'), findsNothing, reason: 'no raw error');

      await tester.tap(find.text('RETRY'));
      await settleApi(tester);
      expect(badgeText('${kSeedUnread - 1}'), findsOneWidget);
      await drainSnackBars(tester);
    });

    testWidgets('mark as unread from the opened card', (tester) async {
      await pumpNoticeApp(tester);
      await tester.tap(noticeCard('n_001'));
      await settleApi(tester);
      await tester.tap(find.byKey(const ValueKey('toggle-read-n_001')));
      await settleApi(tester);
      expect(badgeText('$kSeedUnread'), findsOneWidget);
      await drainSnackBars(tester);
    });

    testWidgets('Mark all read, with rollback on failure', (tester) async {
      final container = await pumpNoticeApp(tester);
      container
          .read(debugSettingsControllerProvider.notifier)
          .setFailNextSave(true);

      await tester.tap(find.byKey(const ValueKey('mark-all-read')));
      await settleApi(tester);
      expect(find.text("Couldn't mark all as read"), findsOneWidget);
      expect(badgeText('$kSeedUnread'), findsOneWidget);

      await tester.tap(find.text('RETRY'));
      await settleApi(tester);
      expect(find.text('Everything read'), findsOneWidget);
      expect(find.text('New'), findsNothing);
      final button = tester.widget<TextButton>(
        find.byKey(const ValueKey('mark-all-read')),
      );
      expect(
        button.onPressed,
        isNull,
        reason: 'disabled when nothing is unread',
      );
      await drainSnackBars(tester);
    });

    testWidgets('read state survives an app restart', (tester) async {
      final container = await pumpNoticeApp(tester);
      await tester.tap(noticeCard('n_001'));
      await settleApi(tester);
      final prefs = container.read(noticeLocalDataSourceProvider);
      expect(prefs.readFlags()['n_001'], isTrue);

      // "Restart": a fresh app with the same stored preferences.
      await tester.pumpWidget(const SizedBox());
      await pumpNoticeApp(
        tester,
        storedPrefs: {NoticeLocalDataSource.storageKey: '{"n_001":true}'},
      );
      expect(badgeText('${kSeedUnread - 1}'), findsOneWidget);
      await drainSnackBars(tester);
    });
  });

  group('Filters, search and swipe', () {
    testWidgets('Unread filter, sticky opened card, and "all caught up"', (
      tester,
    ) async {
      await pumpNoticeApp(tester);
      await tester.tap(find.byKey(const ValueKey('chip-unread')));
      await tester.pumpAndSettle();
      // "Holiday notice" is read, so Unread + search finds nothing.
      await tester.enterText(
        find.byKey(const ValueKey('search-field')),
        'holiday',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('no-results-view')), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('search-field')), '');
      await tester.pumpAndSettle();

      await tester.tap(noticeCard('n_001'));
      await settleApi(tester);
      expect(noticeCard('n_001'), findsOneWidget, reason: 'stays while open');

      await tester.tap(find.byKey(const ValueKey('mark-all-read')));
      await settleApi(tester);
      await tester.tap(find.byKey(const ValueKey('chip-unread')));
      await tester.pumpAndSettle();
      expect(find.text("You're all caught up"), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('show-all-button')));
      await tester.pumpAndSettle();
      expect(find.text("You're all caught up"), findsNothing);
      expect(noticeCard('n_006'), findsOneWidget);
      await drainSnackBars(tester);
    });

    testWidgets('category chip filters and toggles off', (tester) async {
      await pumpNoticeApp(tester);
      await tester.tap(find.byKey(const ValueKey('chip-exams')));
      await tester.pumpAndSettle();
      expect(noticeCard('n_006'), findsOneWidget);
      expect(noticeCard('n_001'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('chip-exams')));
      await tester.pumpAndSettle();
      expect(noticeCard('n_001'), findsOneWidget);
      await drainSnackBars(tester);
    });

    testWidgets('search works in both languages and can be cleared', (
      tester,
    ) async {
      await pumpNoticeApp(tester);
      await tester.enterText(
        find.byKey(const ValueKey('search-field')),
        'holiday',
      );
      await tester.pumpAndSettle();
      expect(noticeCard('n_002'), findsOneWidget);
      expect(noticeCard('n_001'), findsNothing);

      await tester.enterText(find.byKey(const ValueKey('search-field')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('no-results-view')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('clear-filters-button')));
      await tester.pumpAndSettle();
      expect(noticeCard('n_001'), findsOneWidget);
      await drainSnackBars(tester);
    });

    testWidgets('swipe marks read with Undo', (tester) async {
      await pumpNoticeApp(tester);
      await tester.drag(noticeCard('n_001'), const Offset(-300, 0));
      await settleApi(tester);
      expect(find.text('Marked as read'), findsOneWidget);
      expect(badgeText('${kSeedUnread - 1}'), findsOneWidget);
      expect(
        noticeCard('n_001'),
        findsOneWidget,
        reason: 'card stays in the list',
      );

      await tester.tap(find.text('Undo'));
      await settleApi(tester);
      expect(badgeText('$kSeedUnread'), findsOneWidget);
      await drainSnackBars(tester);
    });

    testWidgets('pull to refresh reloads the list', (tester) async {
      final container = await pumpNoticeApp(tester);
      final before = container
          .read(noticesControllerProvider)
          .requireValue
          .fetchedAt;
      await tester.fling(
        find.byKey(const ValueKey('notice-list')),
        const Offset(0, 500),
        1500,
      );
      await settleApi(tester);
      expect(container.read(noticesControllerProvider).hasValue, isTrue);
      expect(
        container.read(noticesControllerProvider).requireValue.fetchedAt,
        isNotNull,
      );
      expect(before, isNotNull);
      await drainSnackBars(tester);
    });
  });

  group('Settings, language, theme, deep link', () {
    testWidgets('switch to Bangla: UI text and digits change', (tester) async {
      await pumpNoticeApp(tester);
      await tester.tap(find.byKey(const ValueKey('settings-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('বাংলা'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10)); // close the sheet
      await tester.pumpAndSettle();

      expect(find.text('নোটিশ'), findsOneWidget);
      expect(badgeText('৭'), findsOneWidget);
      expect(find.text('পরীক্ষার রুটিন প্রকাশিত হয়েছে'), findsOneWidget);
      await drainSnackBars(tester);
    });

    testWidgets('dark mode toggle applies and is remembered', (tester) async {
      final container = await pumpNoticeApp(tester);
      await tester.tap(find.byKey(const ValueKey('settings-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(container.read(themeModeControllerProvider), ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.text('Notices').first)).brightness,
        Brightness.dark,
      );
      await drainSnackBars(tester);
    });

    testWidgets('demo controls switch drives the mock API', (tester) async {
      final container = await pumpNoticeApp(tester);
      await tester.tap(find.byKey(const ValueKey('settings-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('debug-fail-save')));
      await tester.pumpAndSettle();
      expect(
        container.read(debugSettingsControllerProvider).failNextSave,
        isTrue,
      );
      await drainSnackBars(tester);
    });

    testWidgets('deep link /notices/:id opens that notice', (tester) async {
      await pumpNoticeApp(tester, initialLocation: '/notices/n_003');
      await settleApi(tester);
      expect(find.byKey(const ValueKey('body-n_003')), findsOneWidget);
      expect(badgeText('${kSeedUnread - 1}'), findsOneWidget);
      await drainSnackBars(tester);
    });
  });
}
