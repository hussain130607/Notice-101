import 'dart:convert';

import '../../../../core/debug/debug_settings.dart';
import '../../../../core/network/connectivity_probe.dart';

/// Brief: "Comment out the Mock API response to trigger the empty state."
/// Set this to `false` (or use Demo controls › Empty API response) to make
/// `GET /notices` answer with an empty list.
const bool kServeMockNotices = true;

/// Thrown when the device is (or pretends to be) offline. The Dio adapter turns
/// it into a `DioExceptionType.connectionError`.
class MockOfflineException implements Exception {
  const MockOfflineException();
}

/// A plain HTTP-like answer from the fake server.
class MockResponse {
  const MockResponse(this.statusCode, this.body);
  final int statusCode;
  final Map<String, dynamic> body;
}

/// A tiny in-memory notice API.
///
/// * Seeds itself from the bundled JSON on first use.
/// * Keeps read flags in memory, so after a successful POST the next GET
///   returns the new state (as the brief asks).
/// * Starts from the flags saved on the device, so it agrees with local
///   storage after an app restart.
/// * Never fails at random: it fails only when Demo controls ask it to.
class MockNoticeServer {
  MockNoticeServer({
    required Future<String> Function() loadSeed,
    required MockControls controls,
    required ConnectivityProbe probe,
    Map<String, bool> Function()? persistedFlags,
    DateTime Function()? clock,
  }) : _loadSeed = loadSeed,
       _controls = controls,
       _probe = probe,
       _persistedFlags = persistedFlags ?? (() => const {}),
       _clock = clock ?? DateTime.now;

  final Future<String> Function() _loadSeed;
  final MockControls _controls;
  final ConnectivityProbe _probe;
  final Map<String, bool> Function() _persistedFlags;
  final DateTime Function() _clock;

  /// Notices keyed by id, in feed order.
  Map<String, Map<String, dynamic>>? _store;
  DateTime? _seedServerTime;

  /// Forgets the in-memory state; the next call re-seeds from the JSON.
  void reset() {
    _store = null;
    _seedServerTime = null;
  }

  Future<MockResponse> handle(String method, Uri uri) async {
    final settings = _controls.current;
    await Future<void>.delayed(settings.latency);

    if (settings.simulateOffline) throw const MockOfflineException();
    if (settings.checkRealConnection && !await _probe.hasInternet()) {
      throw const MockOfflineException();
    }

    await _ensureSeeded();
    final path = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final verb = method.toUpperCase();

    // GET /notices[?filter=unread]
    if (verb == 'GET' && path.length == 1 && path.first == 'notices') {
      if (_controls.consumeFailNextLoad()) {
        return const MockResponse(503, {'message': 'Service unavailable'});
      }
      final unreadOnly = uri.queryParameters['filter'] == 'unread';
      return MockResponse(200, _feed(unreadOnly: unreadOnly));
    }

    if (verb == 'POST' && path.isNotEmpty && path.first == 'notices') {
      // POST /notices/read-all
      if (path.length == 2 && path[1] == 'read-all') {
        if (_controls.consumeFailNextSave()) {
          return const MockResponse(500, {'message': 'Could not save'});
        }
        var updated = 0;
        for (final n in _store!.values) {
          if (n['is_read'] != true) {
            n['is_read'] = true;
            updated++;
          }
        }
        return MockResponse(200, {'updated': updated});
      }

      // POST /notices/{id}/read  and  POST /notices/{id}/unread
      if (path.length == 3 && (path[2] == 'read' || path[2] == 'unread')) {
        final notice = _store![path[1]];
        if (notice == null) {
          return const MockResponse(404, {'message': 'Notice not found'});
        }
        if (_controls.consumeFailNextSave()) {
          return const MockResponse(500, {'message': 'Could not save'});
        }
        final isRead = path[2] == 'read';
        notice['is_read'] = isRead;
        return MockResponse(200, {'id': path[1], 'is_read': isRead});
      }
    }

    return const MockResponse(404, {'message': 'Not found'});
  }

  Future<void> _ensureSeeded() async {
    if (_store != null) return;
    final json = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    _seedServerTime = DateTime.tryParse(json['server_time'] as String? ?? '');
    final saved = _persistedFlags();
    _store = {
      for (final raw in (json['notices'] as List).cast<Map<String, dynamic>>())
        raw['id'] as String: {
          ...raw,
          if (saved.containsKey(raw['id'])) 'is_read': saved[raw['id']],
        },
    };
  }

  Map<String, dynamic> _feed({required bool unreadOnly}) {
    final now = _clock();
    // Shift the fixed dates in the JSON so they stay "2 h ago", "Yesterday"…
    // relative to today, whatever day the app is opened.
    final shift = _seedServerTime == null
        ? Duration.zero
        : now.difference(_seedServerTime!);

    final all = _store!.values
        .where((n) => !unreadOnly || n['is_read'] != true)
        .map((n) {
          final published = DateTime.tryParse(n['published_at'] as String);
          return {
            ...n,
            if (published != null)
              'published_at': published.add(shift).toIso8601String(),
          };
        })
        .toList();

    // To see the empty state "the brief way", comment out the next line and
    // uncomment the one after it.
    final notices = kServeMockNotices && !_controls.current.emptyResponse
        ? all
        : <Map<String, dynamic>>[];
    // final notices = <Map<String, dynamic>>[];

    return {'server_time': now.toIso8601String(), 'notices': notices};
  }
}
