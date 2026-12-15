import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/bootstrap.dart';
import 'package:notice_101/app/router.dart';
import 'package:notice_101/core/debug/debug_settings.dart';
import 'package:notice_101/core/network/connectivity_probe.dart';
import 'package:notice_101/core/utils/clock.dart';
import 'package:notice_101/features/notices/data/notice_data_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fixed "now" for stable labels: the same instant as the seed's server_time.
final DateTime kTestNow = DateTime.parse('2026-12-16T12:00:00+06:00').toLocal();

/// Reads translations from disk, so tests don't wait on the asset bundle.
class FileAssetLoader extends AssetLoader {
  const FileAssetLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync())
          as Map<String, dynamic>;
}

/// Starts the given debug settings (e.g. a zero delay) instead of the defaults.
class _SeededDebugSettings extends DebugSettingsController {
  _SeededDebugSettings(this._initial);
  final DebugSettings _initial;

  @override
  DebugSettings build() => _initial;
}

/// Phone sizes used for the responsiveness checks (logical pixels).
const Map<String, Size> kPhoneSizes = {
  'small_320x568': Size(320, 568),
  'android_360x740': Size(360, 740),
  'iphone_390x844': Size(390, 844),
  'large_412x915': Size(412, 915),
};

bool _setUpDone = false;
final String _seed = File('assets/mock/notices.json').readAsStringSync();

Future<void> setUpTestEnvironment() async {
  if (_setUpDone) return;
  _setUpDone = true;
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
}

/// Pumps the whole app, wired to the real mock API (no network, fixed clock).
/// Returns the [ProviderContainer] so tests can flip demo controls.
Future<ProviderContainer> pumpNoticeApp(
  WidgetTester tester, {
  Map<String, Object> storedPrefs = const {},
  DebugSettings debug = const DebugSettings(latency: Duration.zero),
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
  double textScale = 1,
  String initialLocation = '/',
  bool settle = true,
}) async {
  await setUpTestEnvironment();
  SharedPreferences.setMockInitialValues(storedPrefs);
  final prefs = await SharedPreferences.getInstance();

  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final router = buildRouter(initialLocation: initialLocation);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    buildApp(
      prefs: prefs,
      assetLoader: const FileAssetLoader(),
      startLocale: locale,
      saveLocale: false,
      extraOverrides: [
        connectivityProbeProvider.overrideWithValue(const AlwaysOnlineProbe()),
        seedLoaderProvider.overrideWithValue(() async => _seed),
        clockProvider.overrideWithValue(() => kTestNow),
        debugSettingsControllerProvider.overrideWith(
          () => _SeededDebugSettings(debug),
        ),
        appRouterProvider.overrideWithValue(router),
      ],
    ),
  );
  // Let easy_localization load its strings.
  await tester.pump();
  await tester.pump();
  if (settle) await tester.pumpAndSettle();

  return ProviderScope.containerOf(tester.element(find.byType(NoticeApp)));
}

/// Pumps frames until the mock API's delay has passed and the UI is idle.
Future<void> settleApi(
  WidgetTester tester, [
  Duration delay = Duration.zero,
]) async {
  await tester.pump(delay);
  await tester.pumpAndSettle();
}

Finder noticeCard(String id) => find.byKey(ValueKey('notice-$id'));

/// Number of unread notices in the seed JSON.
const int kSeedUnread = 7;
const int kSeedTotal = 12;

/// Lets snackbar timers run out so no timer is left when a test ends.
Future<void> drainSnackBars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}
