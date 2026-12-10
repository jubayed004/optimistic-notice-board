// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debug_switches.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One set of switches for the whole app run; the mock API and the debug sheet share it.

@ProviderFor(debugSwitches)
final debugSwitchesProvider = DebugSwitchesProvider._();

/// One set of switches for the whole app run; the mock API and the debug sheet share it.

final class DebugSwitchesProvider
    extends $FunctionalProvider<DebugSwitches, DebugSwitches, DebugSwitches>
    with $Provider<DebugSwitches> {
  /// One set of switches for the whole app run; the mock API and the debug sheet share it.
  DebugSwitchesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugSwitchesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugSwitchesHash();

  @$internal
  @override
  $ProviderElement<DebugSwitches> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DebugSwitches create(Ref ref) {
    return debugSwitches(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DebugSwitches value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DebugSwitches>(value),
    );
  }
}

String _$debugSwitchesHash() => r'9f97444fea2e3543c519c3b4453df6278aea8444';
