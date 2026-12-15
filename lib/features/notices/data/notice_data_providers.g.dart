// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(connectivityProbe)
final connectivityProbeProvider = ConnectivityProbeProvider._();

final class ConnectivityProbeProvider
    extends
        $FunctionalProvider<
          ConnectivityProbe,
          ConnectivityProbe,
          ConnectivityProbe
        >
    with $Provider<ConnectivityProbe> {
  ConnectivityProbeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectivityProbeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectivityProbeHash();

  @$internal
  @override
  $ProviderElement<ConnectivityProbe> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConnectivityProbe create(Ref ref) {
    return connectivityProbe(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectivityProbe value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectivityProbe>(value),
    );
  }
}

String _$connectivityProbeHash() => r'13c5da78d1b8d53ce5d6cddbb1a75d1ec0d5763c';

@ProviderFor(noticeLocalDataSource)
final noticeLocalDataSourceProvider = NoticeLocalDataSourceProvider._();

final class NoticeLocalDataSourceProvider
    extends
        $FunctionalProvider<
          NoticeLocalDataSource,
          NoticeLocalDataSource,
          NoticeLocalDataSource
        >
    with $Provider<NoticeLocalDataSource> {
  NoticeLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<NoticeLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticeLocalDataSource create(Ref ref) {
    return noticeLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeLocalDataSource>(value),
    );
  }
}

String _$noticeLocalDataSourceHash() =>
    r'b0d6cf9d01c33b29847bec4a9c30be49337a7497';

@ProviderFor(seedLoader)
final seedLoaderProvider = SeedLoaderProvider._();

final class SeedLoaderProvider
    extends $FunctionalProvider<SeedLoader, SeedLoader, SeedLoader>
    with $Provider<SeedLoader> {
  SeedLoaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'seedLoaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$seedLoaderHash();

  @$internal
  @override
  $ProviderElement<SeedLoader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SeedLoader create(Ref ref) {
    return seedLoader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SeedLoader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SeedLoader>(value),
    );
  }
}

String _$seedLoaderHash() => r'fe2952ddb68e0095f8a4568ca52598a7f337e41f';

@ProviderFor(mockNoticeServer)
final mockNoticeServerProvider = MockNoticeServerProvider._();

final class MockNoticeServerProvider
    extends
        $FunctionalProvider<
          MockNoticeServer,
          MockNoticeServer,
          MockNoticeServer
        >
    with $Provider<MockNoticeServer> {
  MockNoticeServerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockNoticeServerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockNoticeServerHash();

  @$internal
  @override
  $ProviderElement<MockNoticeServer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MockNoticeServer create(Ref ref) {
    return mockNoticeServer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockNoticeServer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockNoticeServer>(value),
    );
  }
}

String _$mockNoticeServerHash() => r'b1abdc7f3ef7394171bacb6b24e9d5407757399b';

@ProviderFor(noticeDio)
final noticeDioProvider = NoticeDioProvider._();

final class NoticeDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  NoticeDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return noticeDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$noticeDioHash() => r'22f752fe2f2830cb6e59ee40f759f2c7a5b59d24';
