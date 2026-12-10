// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noticeRepositoryImpl)
final noticeRepositoryImplProvider = NoticeRepositoryImplProvider._();

final class NoticeRepositoryImplProvider
    extends
        $FunctionalProvider<
          NoticeRepositoryImpl,
          NoticeRepositoryImpl,
          NoticeRepositoryImpl
        >
    with $Provider<NoticeRepositoryImpl> {
  NoticeRepositoryImplProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryImplProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryImplHash();

  @$internal
  @override
  $ProviderElement<NoticeRepositoryImpl> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticeRepositoryImpl create(Ref ref) {
    return noticeRepositoryImpl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepositoryImpl value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepositoryImpl>(value),
    );
  }
}

String _$noticeRepositoryImplHash() =>
    r'9d9889a68496090f4e0beab7f28d179ca4259ff0';
