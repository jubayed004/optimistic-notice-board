// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Which address shows which screen. The brief has one screen, so one route.
///
/// A notice opens in place inside the list, so there is deliberately no `/notices/:id` route.

@ProviderFor(router)
final routerProvider = RouterProvider._();

/// Which address shows which screen. The brief has one screen, so one route.
///
/// A notice opens in place inside the list, so there is deliberately no `/notices/:id` route.

final class RouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Which address shows which screen. The brief has one screen, so one route.
  ///
  /// A notice opens in place inside the list, so there is deliberately no `/notices/:id` route.
  RouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return router(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$routerHash() => r'3d365f64a95d4fced3eec0894f5257989ac5e84e';
