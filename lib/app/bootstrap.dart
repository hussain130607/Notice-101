import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/storage/preferences.dart';
import '../features/notices/data/notice_data_providers.dart';
import '../features/notices/domain/repositories/notice_repository.dart';
import 'app.dart';

const supportedLocales = [Locale('en'), Locale('bn')];
const translationsPath = 'assets/translations';

/// Composition root: the only place that knows which data implementation
/// backs the domain's repository interface.
List<Override> appOverrides(SharedPreferences prefs) => [
  sharedPreferencesProvider.overrideWithValue(prefs),
  noticeRepositoryProvider.overrideWith(createNoticeRepository),
];

/// The widget tree, shared by `main()` and the tests.
Widget buildApp({
  required SharedPreferences prefs,
  List<Override> extraOverrides = const [],
  AssetLoader assetLoader = const RootBundleAssetLoader(),
  Locale startLocale = const Locale('en'),
  bool saveLocale = true,
}) {
  return EasyLocalization(
    supportedLocales: supportedLocales,
    path: translationsPath,
    fallbackLocale: supportedLocales.first,
    startLocale: startLocale,
    saveLocale: saveLocale,
    useOnlyLangCode: true,
    assetLoader: assetLoader,
    child: ProviderScope(
      // Show the error state instead of silently retrying failed loads.
      retry: (_, _) => null,
      overrides: [...appOverrides(prefs), ...extraOverrides],
      child: const NoticeApp(),
    ),
  );
}

Future<Widget> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();
  return buildApp(prefs: prefs);
}
