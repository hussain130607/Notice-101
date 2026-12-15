import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_settings.freezed.dart';
part 'debug_settings.g.dart';

/// Default delay of the mock API. The brief asks for 5 seconds so the skeleton
/// stays visible long enough to verify; it can be changed in Demo controls.
const Duration kDefaultMockLatency = Duration(seconds: 5);

@freezed
abstract class DebugSettings with _$DebugSettings {
  const factory DebugSettings({
    /// The next GET fails once, then switches itself off.
    @Default(false) bool failNextLoad,

    /// The next POST (mark read / unread / all) fails once.
    @Default(false) bool failNextSave,

    /// The API answers with an empty list (shows the empty state).
    @Default(false) bool emptyResponse,

    /// Every call fails as if there were no connection.
    @Default(false) bool simulateOffline,

    /// Before answering, the mock API checks the device's real internet, so
    /// turning Wi-Fi/data off shows the error state as the brief describes.
    @Default(true) bool checkRealConnection,
    @Default(kDefaultMockLatency) Duration latency,
  }) = _DebugSettings;
}

/// What the mock API needs from the demo controls. Defined here (core) so the
/// data layer depends on an interface, not on the presentation layer.
abstract interface class MockControls {
  DebugSettings get current;

  /// Returns true (and resets the flag) if the next load should fail.
  bool consumeFailNextLoad();

  /// Returns true (and resets the flag) if the next save should fail.
  bool consumeFailNextSave();
}

@Riverpod(keepAlive: true)
class DebugSettingsController extends _$DebugSettingsController
    implements MockControls {
  @override
  DebugSettings build() => const DebugSettings();

  @override
  DebugSettings get current => state;

  void setFailNextLoad(bool v) => state = state.copyWith(failNextLoad: v);
  void setFailNextSave(bool v) => state = state.copyWith(failNextSave: v);
  void setEmptyResponse(bool v) => state = state.copyWith(emptyResponse: v);
  void setSimulateOffline(bool v) => state = state.copyWith(simulateOffline: v);
  void setCheckRealConnection(bool v) =>
      state = state.copyWith(checkRealConnection: v);
  void setLatency(Duration v) => state = state.copyWith(latency: v);

  @override
  bool consumeFailNextLoad() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  @override
  bool consumeFailNextSave() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }
}
