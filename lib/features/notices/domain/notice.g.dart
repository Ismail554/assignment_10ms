// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Notice _$NoticeFromJson(Map<String, dynamic> json) => _Notice(
  id: json['id'] as String,
  category: $enumDecode(
    _$NoticeCategoryEnumMap,
    json['category'],
    unknownValue: NoticeCategory.general,
  ),
  titleEn: json['title_en'] as String,
  titleBn: json['title_bn'] as String,
  bodyEn: json['body_en'] as String,
  bodyBn: json['body_bn'] as String,
  publishedAt: json['published_at'] as String,
  isRead: json['is_read'] as bool,
);

Map<String, dynamic> _$NoticeToJson(_Notice instance) => <String, dynamic>{
  'id': instance.id,
  'category': _$NoticeCategoryEnumMap[instance.category]!,
  'title_en': instance.titleEn,
  'title_bn': instance.titleBn,
  'body_en': instance.bodyEn,
  'body_bn': instance.bodyBn,
  'published_at': instance.publishedAt,
  'is_read': instance.isRead,
};

const _$NoticeCategoryEnumMap = {
  NoticeCategory.classes: 'classes',
  NoticeCategory.exams: 'exams',
  NoticeCategory.general: 'general',
};

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryHash() => r'0b6a535e1ef6d5ba8eda859eb121a0b199029fbf';
