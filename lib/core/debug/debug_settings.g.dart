// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debug_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DebugSettingsController)
final debugSettingsControllerProvider = DebugSettingsControllerProvider._();

final class DebugSettingsControllerProvider
    extends $NotifierProvider<DebugSettingsController, DebugSettings> {
  DebugSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugSettingsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugSettingsControllerHash();

  @$internal
  @override
  DebugSettingsController create() => DebugSettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DebugSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DebugSettings>(value),
    );
  }
}

String _$debugSettingsControllerHash() =>
    r'b8b0f662f4e641c6a7f28e9fe00a5f9dec657d2d';

abstract class _$DebugSettingsController extends $Notifier<DebugSettings> {
  DebugSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DebugSettings, DebugSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DebugSettings, DebugSettings>,
              DebugSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
