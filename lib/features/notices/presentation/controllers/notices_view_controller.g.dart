// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_view_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The screen's own state, and the actions that touch it as well as the notices.

@ProviderFor(NoticesViewController)
final noticesViewControllerProvider = NoticesViewControllerProvider._();

/// The screen's own state, and the actions that touch it as well as the notices.
final class NoticesViewControllerProvider
    extends $NotifierProvider<NoticesViewController, NoticesViewState> {
  /// The screen's own state, and the actions that touch it as well as the notices.
  NoticesViewControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesViewControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesViewControllerHash();

  @$internal
  @override
  NoticesViewController create() => NoticesViewController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesViewState>(value),
    );
  }
}

String _$noticesViewControllerHash() =>
    r'a947f841d545d025d326b53406ab238325d76dd7';

/// The screen's own state, and the actions that touch it as well as the notices.

abstract class _$NoticesViewController extends $Notifier<NoticesViewState> {
  NoticesViewState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticesViewState, NoticesViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticesViewState, NoticesViewState>,
              NoticesViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The cards to show for the chip that is on.

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// The cards to show for the chip that is on.

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  /// The cards to show for the chip that is on.
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'7669b4ddde7c6e2f4b7855bb65621db5e28d4fc7';
