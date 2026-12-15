// Runs the real app on a phone or emulator:
//   flutter test integration_test
// It uses the real asset bundle, real local storage and the real mock API
// (with a short delay), and walks through every main CTA.
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/bootstrap.dart';
import 'package:notice_101/core/debug/debug_settings.dart';
import 'package:notice_101/core/network/connectivity_probe.dart';
import 'package:notice_101/features/notices/data/notice_data_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FastDebug extends DebugSettingsController {
  @override
  DebugSettings build() =>
      const DebugSettings(latency: Duration(milliseconds: 500));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> launch(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      buildApp(
        prefs: prefs,
        saveLocale: false,
        extraOverrides: [
          debugSettingsControllerProvider.overrideWith(_FastDebug.new),
          connectivityProbeProvider.overrideWithValue(
            const AlwaysOnlineProbe(),
          ),
        ],
      ),
    );
    await _waitFor(tester, find.byKey(const ValueKey('notice-n_006')));
    await _settle(tester); // let the header measure itself
    return ProviderScope.containerOf(tester.element(find.byType(NoticeApp)));
  }

  testWidgets('open, rollback, mark all, filter, language', (tester) async {
    final container = await launch(tester);

    // Open in place.
    await tester.tap(find.byKey(const ValueKey('notice-n_006')));
    await _waitFor(tester, find.byKey(const ValueKey('body-n_006')));

    // Failed save rolls back with Retry.
    container
        .read(debugSettingsControllerProvider.notifier)
        .setFailNextSave(true);
    await tester.tap(find.byKey(const ValueKey('notice-n_001')));
    await _waitFor(tester, find.text("Couldn't mark as read"));
    await tester.tap(find.text('RETRY'));
    await tester.pump(const Duration(seconds: 1));

    // Mark all read, then the Unread filter shows "all caught up".
    await tester.tap(find.byKey(const ValueKey('mark-all-read')));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('chip-unread')));
    await _waitFor(tester, find.text("You're all caught up"));
    await tester.tap(find.byKey(const ValueKey('show-all-button')));
    await _settle(tester);

    // Bangla.
    await tester.tap(find.byKey(const ValueKey('settings-button')));
    await _settle(tester);
    await tester.tap(find.text('বাংলা'));
    await _settle(tester);
    await tester.tapAt(const Offset(20, 20));
    await _settle(tester);
    expect(find.text('নোটিশ'), findsOneWidget);
  });
}

Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  expect(finder, findsWidgets);
}

/// The ambient background animates forever, so pumpAndSettle would never
/// return on a device; pump for a fixed time instead.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
