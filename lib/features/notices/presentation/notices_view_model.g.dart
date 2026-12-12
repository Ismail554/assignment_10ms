// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoticesViewModel)
final noticesViewModelProvider = NoticesViewModelProvider._();

final class NoticesViewModelProvider
    extends $AsyncNotifierProvider<NoticesViewModel, NoticesState> {
  NoticesViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesViewModelHash();

  @$internal
  @override
  NoticesViewModel create() => NoticesViewModel();
}

String _$noticesViewModelHash() => r'18ebea059c5f6e3087af4823ebc12f23f3714481';

abstract class _$NoticesViewModel extends $AsyncNotifier<NoticesState> {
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
