import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/utils/clock.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notices_controller.dart';

import '../helpers/fake_repository.dart';

void main() {
  late FakeNoticeRepository repo;
  late ProviderContainer container;

  NoticesState stateOf() =>
      container.read(noticesControllerProvider).requireValue;
  NoticesController ctrl() =>
      container.read(noticesControllerProvider.notifier);
  bool isRead(String id) =>
      stateOf().notices.firstWhere((n) => n.id == id).isRead;

  setUp(() async {
    repo = FakeNoticeRepository([
      makeNotice('a'),
      makeNotice('b'),
      makeNotice('c', isRead: true),
    ]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        noticeRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 16, 12)),
      ],
    );
    addTearDown(container.dispose);
    await container.read(noticesControllerProvider.future);
  });

  test('loads notices through the repository', () {
    expect(stateOf().notices, hasLength(3));
    expect(stateOf().unreadCount, 2);
    expect(repo.fetchCalls, 1);
  });

  group('mark as read', () {
    test('updates the UI before the save finishes (optimistic)', () async {
      repo.gate = Completer<void>();
      final future = ctrl().markRead('a');

      expect(isRead('a'), isTrue, reason: 'read straight away');
      expect(stateOf().unreadCount, 1, reason: 'badge counts down at once');
      expect(stateOf().pendingIds, contains('a'));

      repo.gate!.complete();
      expect(await future, ActionResult.done);
      expect(stateOf().pendingIds, isEmpty);
      expect(isRead('a'), isTrue);
    });

    test('rolls back when the save fails', () async {
      repo.nextSaveError = const ServerFailure(500);
      final result = await ctrl().markRead('a');

      expect(result, ActionResult.failed);
      expect(isRead('a'), isFalse, reason: 'becomes unread again');
      expect(stateOf().unreadCount, 2);
      expect(stateOf().pendingIds, isEmpty);
    });

    test('ignores a second tap while the first save is running', () async {
      repo.gate = Completer<void>();
      final first = ctrl().markRead('a');
      final second = await ctrl().markRead('a');

      expect(second, ActionResult.skipped);
      repo.gate!.complete();
      expect(await first, ActionResult.done);
      expect(repo.saveCalls, ['read:a'], reason: 'only one request was sent');
    });

    test('skips notices that are already read', () async {
      expect(await ctrl().markRead('c'), ActionResult.skipped);
      expect(repo.saveCalls, isEmpty);
    });

    test('retry after a failure succeeds', () async {
      repo.nextSaveError = const NetworkFailure();
      expect(await ctrl().markRead('a'), ActionResult.failed);
      expect(await ctrl().markRead('a'), ActionResult.done);
      expect(isRead('a'), isTrue);
    });
  });

  group('mark as unread', () {
    test('flips a read notice and rolls back on failure', () async {
      expect(await ctrl().markUnread('c'), ActionResult.done);
      expect(isRead('c'), isFalse);

      repo.nextSaveError = const ServerFailure(500);
      await ctrl().markRead('c');
      expect(isRead('c'), isFalse, reason: 'failed read rolled back');
    });
  });

  group('mark all read', () {
    test('marks every unread notice at once', () async {
      repo.gate = Completer<void>();
      final future = ctrl().markAllRead();

      expect(stateOf().unreadCount, 0);
      expect(stateOf().markingAll, isTrue);

      repo.gate!.complete();
      expect(await future, ActionResult.done);
      expect(stateOf().markingAll, isFalse);
    });

    test('restores exactly the notices that were unread on failure', () async {
      repo.nextSaveError = const ServerFailure(500);
      expect(await ctrl().markAllRead(), ActionResult.failed);

      expect(isRead('a'), isFalse);
      expect(isRead('b'), isFalse);
      expect(isRead('c'), isTrue, reason: 'was already read, stays read');
    });

    test('is protected against double taps', () async {
      repo.gate = Completer<void>();
      final first = ctrl().markAllRead();
      expect(await ctrl().markAllRead(), ActionResult.skipped);
      expect(await ctrl().markRead('a'), ActionResult.skipped);
      repo.gate!.complete();
      await first;
      expect(repo.saveCalls, ['read-all']);
    });

    test('does nothing when everything is read', () async {
      await ctrl().markAllRead();
      expect(await ctrl().markAllRead(), ActionResult.skipped);
    });
  });

  group('loading', () {
    test('a failed first load ends in an error, and retry recovers', () async {
      final failing = FakeNoticeRepository([makeNotice('x')])
        ..nextFetchError = const NetworkFailure();
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [noticeRepositoryProvider.overrideWithValue(failing)],
      );
      addTearDown(c.dispose);

      await expectLater(
        c.read(noticesControllerProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
      expect(c.read(noticesControllerProvider).hasError, isTrue);

      await c.read(noticesControllerProvider.notifier).retry();
      expect(
        c.read(noticesControllerProvider).requireValue.notices,
        hasLength(1),
      );
    });

    test('a failed refresh keeps the current list', () async {
      repo.nextFetchError = const NetworkFailure();
      expect(await ctrl().refresh(), isFalse);
      expect(stateOf().notices, hasLength(3));
    });

    test('a refresh during a save keeps the optimistic value', () async {
      repo.gate = Completer<void>();
      final save = ctrl().markRead('a');
      // The fake server still says "a" is unread while the save is held.
      expect(await ctrl().refresh(), isTrue);
      expect(isRead('a'), isTrue);
      repo.gate!.complete();
      await save;
    });
  });
}
