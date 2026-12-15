import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/debug/debug_settings.dart';

import '../helpers/test_app.dart';

/// Layout checks on several phone sizes, in both languages and with large
/// text. Any RenderFlex overflow throws and fails the test, so these runs
/// double as an "is anything clipped or overlapping?" check.
void main() {
  const locales = [Locale('en'), Locale('bn')];
  const textScales = [1.0, 1.3];

  void expectInsideScreen(WidgetTester tester, Finder finder, Size screen) {
    for (final element in finder.evaluate()) {
      final box = element.renderObject! as RenderBox;
      // Includes any scaling (e.g. FittedBox) applied by ancestors.
      final rect = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
      expect(
        rect.left,
        greaterThanOrEqualTo(-0.5),
        reason: '$finder starts off-screen',
      );
      expect(
        rect.right,
        lessThanOrEqualTo(screen.width + 0.5),
        reason: '$finder runs off the right edge',
      );
    }
  }

  for (final entry in kPhoneSizes.entries) {
    for (final locale in locales) {
      for (final scale in textScales) {
        final name = '${entry.key} ${locale.languageCode} x$scale';

        testWidgets('list + opened card fit: $name', (tester) async {
          await pumpNoticeApp(
            tester,
            size: entry.value,
            locale: locale,
            textScale: scale,
          );

          // Header sits above the first card (no overlap).
          final header = tester.getRect(find.byKey(const ValueKey('chip-all')));
          final firstCard = tester.getRect(noticeCard('n_006'));
          expect(
            firstCard.top,
            greaterThan(header.bottom),
            reason: 'first card hidden under header',
          );

          // Every visible card and chip stays inside the screen width.
          expectInsideScreen(
            tester,
            find.byKey(const ValueKey('notice-n_006')),
            entry.value,
          );
          expectInsideScreen(
            tester,
            find.byKey(const ValueKey('chip-unread')),
            entry.value,
          );
          expectInsideScreen(
            tester,
            find.byKey(const ValueKey('mark-all-read')),
            entry.value,
          );

          // Open a card with an attachment (longest content).
          await tester.tap(noticeCard('n_006'));
          await settleApi(tester);
          expectInsideScreen(
            tester,
            find.byKey(const ValueKey('attachment-chip')),
            entry.value,
          );
          expect(tester.takeException(), isNull);
          await drainSnackBars(tester);
        });

        testWidgets('settings sheet fits: $name', (tester) async {
          await pumpNoticeApp(
            tester,
            size: entry.value,
            locale: locale,
            textScale: scale,
          );
          await tester.tap(find.byKey(const ValueKey('settings-button')));
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('settings-sheet')), findsOneWidget);
          expectInsideScreen(
            tester,
            find.byKey(const ValueKey('theme-toggle')),
            entry.value,
          );
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('debug-reset')),
            200,
            scrollable: find.descendant(
              of: find.byKey(const ValueKey('settings-sheet')),
              matching: find.byType(Scrollable),
            ),
          );
          expect(tester.takeException(), isNull);
          await drainSnackBars(tester);
        });

        testWidgets('error and empty views fit: $name', (tester) async {
          await pumpNoticeApp(
            tester,
            size: entry.value,
            locale: locale,
            textScale: scale,
            debug: const DebugSettings(
              latency: Duration.zero,
              failNextLoad: true,
            ),
          );
          expect(find.byKey(const ValueKey('error-view')), findsOneWidget);
          expectInsideScreen(
            tester,
            find.byKey(const ValueKey('retry-button')),
            entry.value,
          );

          await tester.pumpWidget(const SizedBox());
          await pumpNoticeApp(
            tester,
            size: entry.value,
            locale: locale,
            textScale: scale,
            debug: const DebugSettings(
              latency: Duration.zero,
              emptyResponse: true,
            ),
          );
          expect(find.byKey(const ValueKey('empty-view')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await drainSnackBars(tester);
        });
      }
    }
  }
}
