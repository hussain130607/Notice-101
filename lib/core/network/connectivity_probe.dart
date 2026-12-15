import 'connectivity_probe_stub.dart'
    if (dart.library.io) 'connectivity_probe_io.dart'
    as impl;

/// Answers "does this device have internet right now?".
abstract interface class ConnectivityProbe {
  Future<bool> hasInternet();
}

/// The real probe: a DNS lookup on mobile/desktop, always true on web.
class DeviceConnectivityProbe implements ConnectivityProbe {
  const DeviceConnectivityProbe();

  @override
  Future<bool> hasInternet() => impl.hasInternet();
}

/// Used in tests and when the check is switched off.
class AlwaysOnlineProbe implements ConnectivityProbe {
  const AlwaysOnlineProbe();

  @override
  Future<bool> hasInternet() async => true;
}
