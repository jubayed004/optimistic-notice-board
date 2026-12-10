// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Loads the notices and saves reads, optimistically.
///
/// Save methods return the [Failure] when the save did not go through (the screen shows a
/// snackbar with Retry), or null when it went through or there was nothing to do.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Loads the notices and saves reads, optimistically.
///
/// Save methods return the [Failure] when the save did not go through (the screen shows a
/// snackbar with Retry), or null when it went through or there was nothing to do.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesState> {
  /// Loads the notices and saves reads, optimistically.
  ///
  /// Save methods return the [Failure] when the save did not go through (the screen shows a
  /// snackbar with Retry), or null when it went through or there was nothing to do.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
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

String _$noticesControllerHash() => r'62b08be0780153dd0f2b8c3a80c101d82cc4337f';

/// Loads the notices and saves reads, optimistically.
///
/// Save methods return the [Failure] when the save did not go through (the screen shows a
/// snackbar with Retry), or null when it went through or there was nothing to do.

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

/// The unread badge. Counts down the moment a card is opened, and back up on a rollback.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// The unread badge. Counts down the moment a card is opened, and back up on a rollback.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// The unread badge. Counts down the moment a card is opened, and back up on a rollback.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'b152bed8709fc88d6f615a6a51479a5297492cfa';
