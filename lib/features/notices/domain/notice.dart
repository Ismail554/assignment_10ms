import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice.freezed.dart';
part 'notice.g.dart';

enum NoticeCategory { classes, exams, general }

enum NoticeFilter { all, unread, exams, classes, general }

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    @JsonKey(unknownEnumValue: NoticeCategory.general) required NoticeCategory category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required String publishedAt,
    @JsonKey(name: 'is_read') required bool isRead,
  }) = _Notice;

  factory Notice.fromJson(Map<String, dynamic> json) => _$NoticeFromJson(json);

  String titleForLocale(String code) => code == 'bn' ? titleBn : titleEn;
  String bodyForLocale(String code) => code == 'bn' ? bodyBn : bodyEn;
}

enum NoticeFailureKind { network, server, unknown }

class NoticeFailure implements Exception {
  const NoticeFailure(this.kind);
  final NoticeFailureKind kind;

  @override
  String toString() => 'NoticeFailure($kind)';
}

abstract interface class NoticeRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});
  Future<void> markAsRead(String id);
  Future<void> markAsUnread(String id);
  Future<int> markAllAsRead();
  Future<void> clearPersistedReadState();
}

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) =>
    throw UnimplementedError('Override noticeRepositoryProvider in ProviderScope');
