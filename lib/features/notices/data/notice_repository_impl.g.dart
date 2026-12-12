// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(mockNoticeAdapter)
final mockNoticeAdapterProvider = MockNoticeAdapterProvider._();

final class MockNoticeAdapterProvider
    extends
        $FunctionalProvider<
          MockNoticeAdapter,
          MockNoticeAdapter,
          MockNoticeAdapter
        >
    with $Provider<MockNoticeAdapter> {
  MockNoticeAdapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockNoticeAdapterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockNoticeAdapterHash();

  @$internal
  @override
  $ProviderElement<MockNoticeAdapter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MockNoticeAdapter create(Ref ref) {
    return mockNoticeAdapter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockNoticeAdapter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockNoticeAdapter>(value),
    );
  }
}

String _$mockNoticeAdapterHash() => r'a6511882214b5575e66c8cac62cf77222a1ea175';

@ProviderFor(noticesDio)
final noticesDioProvider = NoticesDioProvider._();

final class NoticesDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  NoticesDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return noticesDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$noticesDioHash() => r'f6a27ecbb9200825f20c22e77c3cc613b01f00c7';
