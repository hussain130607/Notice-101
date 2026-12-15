import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_settings.dart';
import 'package:notice_101/core/network/connectivity_probe.dart';
import 'package:notice_101/features/notices/data/datasources/mock_notice_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/mock_notice_server.dart';
import 'package:notice_101/features/notices/data/datasources/notice_local_data_source.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OfflineProbe implements ConnectivityProbe {
  @override
  Future<bool> hasInternet() async => false;
}

void main() {
  final seed = File('assets/mock/notices.json').readAsStringSync();
  final now = DateTime.parse('2026-12-16T12:00:00+06:00');

  late ProviderContainer container;
  late DebugSettingsController controls;
  late SharedPreferences prefs;
  late NoticeLocalDataSource local;

  MockNoticeServer makeServer({
    ConnectivityProbe probe = const AlwaysOnlineProbe(),
  }) => MockNoticeServer(
    loadSeed: () async => seed,
    controls: controls,
    probe: probe,
    persistedFlags: local.readFlags,
    clock: () => now,
  );

  NoticeRepositoryImpl makeRepo(MockNoticeServer server) {
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.test'))
      ..httpClientAdapter = MockNoticeAdapter(server);
    return NoticeRepositoryImpl(
      remote: NoticeRemoteDataSource(dio),
      local: local,
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    local = NoticeLocalDataSource(prefs);
    container = ProviderContainer();
    addTearDown(container.dispose);
    controls = container.read(debugSettingsControllerProvider.notifier)
      ..setLatency(Duration.zero);
  });

  group('MockNoticeServer', () {
    test('GET /notices returns all 12 notices with server_time', () async {
      final res = await makeServer().handle('GET', Uri.parse('/notices'));
      expect(res.statusCode, 200);
      expect(res.body['notices'], hasLength(12));
      expect(res.body['server_time'], isNotNull);
    });

    test('GET /notices?filter=unread returns only unread ones', () async {
      final res = await makeServer().handle(
        'GET',
        Uri.parse('/notices?filter=unread'),
      );
      final notices = (res.body['notices'] as List)
          .cast<Map<String, dynamic>>();
      expect(notices, hasLength(7));
      expect(notices.every((n) => n['is_read'] == false), isTrue);
    });

    test(
      'a successful read is returned by the next GET (in-memory state)',
      () async {
        final server = makeServer();
        final post = await server.handle(
          'POST',
          Uri.parse('/notices/n_001/read'),
        );
        expect(post.body, {'id': 'n_001', 'is_read': true});

        final res = await server.handle('GET', Uri.parse('/notices'));
        final n1 = (res.body['notices'] as List).firstWhere(
          (n) => n['id'] == 'n_001',
        );
        expect(n1['is_read'], isTrue);
      },
    );

    test('POST /notices/read-all reports how many changed', () async {
      final server = makeServer();
      final res = await server.handle('POST', Uri.parse('/notices/read-all'));
      expect(res.body, {'updated': 7});
      final again = await server.handle('POST', Uri.parse('/notices/read-all'));
      expect(again.body, {'updated': 0});
    });

    test('fail-next-load fails exactly once', () async {
      final server = makeServer();
      controls.setFailNextLoad(true);
      expect(
        (await server.handle('GET', Uri.parse('/notices'))).statusCode,
        503,
      );
      expect(
        (await server.handle('GET', Uri.parse('/notices'))).statusCode,
        200,
      );
    });

    test('fail-next-save fails exactly once and changes nothing', () async {
      final server = makeServer();
      controls.setFailNextSave(true);
      expect(
        (await server.handle(
          'POST',
          Uri.parse('/notices/n_001/read'),
        )).statusCode,
        500,
      );
      final res = await server.handle(
        'GET',
        Uri.parse('/notices?filter=unread'),
      );
      expect(res.body['notices'], hasLength(7));
    });

    test('empty response switch returns no notices', () async {
      controls.setEmptyResponse(true);
      final res = await makeServer().handle('GET', Uri.parse('/notices'));
      expect(res.body['notices'], isEmpty);
    });

    test('offline (simulated or real) throws', () async {
      controls.setSimulateOffline(true);
      expect(
        makeServer().handle('GET', Uri.parse('/notices')),
        throwsA(isA<MockOfflineException>()),
      );
      controls.setSimulateOffline(false);
      expect(
        makeServer(probe: _OfflineProbe()).handle('GET', Uri.parse('/notices')),
        throwsA(isA<MockOfflineException>()),
      );
    });

    test('unknown routes and ids answer 404', () async {
      final server = makeServer();
      expect(
        (await server.handle(
          'POST',
          Uri.parse('/notices/nope/read'),
        )).statusCode,
        404,
      );
      expect((await server.handle('GET', Uri.parse('/other'))).statusCode, 404);
    });

    test('starts from the read flags saved on the device', () async {
      await local.setRead('n_001', isRead: true);
      final res = await makeServer().handle('GET', Uri.parse('/notices'));
      final n1 = (res.body['notices'] as List).firstWhere(
        (n) => n['id'] == 'n_001',
      );
      expect(n1['is_read'], isTrue);
    });
  });

  group('NoticeRepositoryImpl', () {
    test('maps the feed to entities, newest first', () async {
      final feed = await makeRepo(makeServer()).fetchNotices();
      expect(feed.notices, hasLength(12));
      expect(feed.notices.first.id, 'n_006');
      for (var i = 1; i < feed.notices.length; i++) {
        expect(
          feed.notices[i - 1].publishedAt.isAfter(
                feed.notices[i].publishedAt,
              ) ||
              feed.notices[i - 1].publishedAt == feed.notices[i].publishedAt,
          isTrue,
        );
      }
      expect(feed.notices.first.link, isNotNull);
    });

    test('unread-only fetch uses the filter endpoint', () async {
      final feed = await makeRepo(makeServer()).fetchNotices(unreadOnly: true);
      expect(feed.notices, hasLength(7));
    });

    test('a successful read is saved to local storage', () async {
      await makeRepo(makeServer()).markRead('n_001');
      expect(local.readFlags(), {'n_001': true});
    });

    test('read state survives a restart (new server + repository)', () async {
      await makeRepo(makeServer()).markRead('n_003');
      final feed = await makeRepo(makeServer()).fetchNotices();
      expect(feed.notices.firstWhere((n) => n.id == 'n_003').isRead, isTrue);
    });

    test('mark all read persists every known notice', () async {
      final repo = makeRepo(makeServer());
      await repo.fetchNotices();
      expect(await repo.markAllRead(), 7);
      expect(local.readFlags().values.where((v) => v), hasLength(12));
    });

    test('a failed save is not written to local storage', () async {
      controls.setFailNextSave(true);
      await expectLater(
        makeRepo(makeServer()).markRead('n_001'),
        throwsA(isA<ServerFailure>()),
      );
      expect(local.readFlags(), isEmpty);
    });

    test(
      'offline maps to NetworkFailure, error status to ServerFailure',
      () async {
        controls.setSimulateOffline(true);
        await expectLater(
          makeRepo(makeServer()).fetchNotices(),
          throwsA(isA<NetworkFailure>()),
        );
        controls
          ..setSimulateOffline(false)
          ..setFailNextLoad(true);
        await expectLater(
          makeRepo(makeServer()).fetchNotices(),
          throwsA(isA<ServerFailure>()),
        );
      },
    );

    test('reset clears saved flags', () async {
      final repo = makeRepo(makeServer());
      await repo.markRead('n_001');
      await repo.resetDemoData();
      expect(local.readFlags(), isEmpty);
    });
  });
}
