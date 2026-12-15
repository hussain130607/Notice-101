import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/debug_settings.dart';
import '../../../core/network/connectivity_probe.dart';
import '../../../core/storage/preferences.dart';
import '../../../core/utils/clock.dart';
import '../domain/repositories/notice_repository.dart';
import 'datasources/mock_notice_adapter.dart';
import 'datasources/mock_notice_server.dart';
import 'datasources/notice_local_data_source.dart';
import 'datasources/notice_remote_data_source.dart';
import 'repositories/notice_repository_impl.dart';

part 'notice_data_providers.g.dart';

const String kMockBaseUrl = 'https://mock-api.notice101.local';
const String kSeedAsset = 'assets/mock/notices.json';

@Riverpod(keepAlive: true)
ConnectivityProbe connectivityProbe(Ref ref) => const DeviceConnectivityProbe();

@Riverpod(keepAlive: true)
NoticeLocalDataSource noticeLocalDataSource(Ref ref) =>
    NoticeLocalDataSource(ref.watch(sharedPreferencesProvider));

/// Where the mock API reads its seed JSON (the bundled asset by default).
typedef SeedLoader = Future<String> Function();

@Riverpod(keepAlive: true)
SeedLoader seedLoader(Ref ref) =>
    () => rootBundle.loadString(kSeedAsset);

@Riverpod(keepAlive: true)
MockNoticeServer mockNoticeServer(Ref ref) {
  final local = ref.watch(noticeLocalDataSourceProvider);
  return MockNoticeServer(
    loadSeed: ref.watch(seedLoaderProvider),
    controls: ref.watch(debugSettingsControllerProvider.notifier),
    probe: ref.watch(connectivityProbeProvider),
    persistedFlags: local.readFlags,
    clock: ref.watch(clockProvider),
  );
}

@Riverpod(keepAlive: true)
Dio noticeDio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: kMockBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      responseType: ResponseType.json,
    ),
  );
  dio.httpClientAdapter = MockNoticeAdapter(
    ref.watch(mockNoticeServerProvider),
  );
  ref.onDispose(dio.close);
  return dio;
}

/// The composition root binds the domain's `noticeRepositoryProvider` to this.
NoticeRepository createNoticeRepository(Ref ref) {
  final server = ref.watch(mockNoticeServerProvider);
  return NoticeRepositoryImpl(
    remote: NoticeRemoteDataSource(ref.watch(noticeDioProvider)),
    local: ref.watch(noticeLocalDataSourceProvider),
    onReset: () async => server.reset(),
  );
}
