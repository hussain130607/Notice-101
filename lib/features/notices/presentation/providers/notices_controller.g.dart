// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the notice list and every change to it.
///
/// Read changes are optimistic: the UI updates at once, the save runs in the
/// background, and on failure the notice goes back to how it was.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Owns the notice list and every change to it.
///
/// Read changes are optimistic: the UI updates at once, the save runs in the
/// background, and on failure the notice goes back to how it was.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesState> {
  /// Owns the notice list and every change to it.
  ///
  /// Read changes are optimistic: the UI updates at once, the save runs in the
  /// background, and on failure the notice goes back to how it was.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'783ee965b0d81e1b6b2d9bc2891859c2a4ecd05c';

/// Owns the notice list and every change to it.
///
/// Read changes are optimistic: the UI updates at once, the save runs in the
/// background, and on failure the notice goes back to how it was.

abstract class _$NoticesController extends $AsyncNotifier<NoticesState> {
  FutureOr<NoticesState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesState>, NoticesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesState>, NoticesState>,
              AsyncValue<NoticesState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
