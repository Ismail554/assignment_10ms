import 'package:assignment/core/app_providers.dart';
import 'package:assignment/features/notices/data/mock_notice_adapter.dart';
import 'package:assignment/features/notices/domain/notice.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_repository_impl.g.dart';

@Riverpod(keepAlive: true)
MockNoticeAdapter mockNoticeAdapter(Ref ref) {
  final debug = ref.read(mockDebugProvider.notifier);
  return MockNoticeAdapter(
    prefs: ref.watch(sharedPreferencesProvider),
    shouldFailLoad: debug.consumeFailNextLoad,
    shouldFailSave: debug.consumeFailNextSave,
    shouldForceEmpty: () => ref.read(mockDebugProvider).forceEmpty,
  );
}

@Riverpod(keepAlive: true)
Dio noticesDio(Ref ref) {
  return Dio(
      BaseOptions(
        baseUrl: 'https://mock.notice101.local',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    )
    ..httpClientAdapter = ref.watch(mockNoticeAdapterProvider)
    ..transformer = SyncTransformer();
}

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({required this.dio, required this.adapter});

  final Dio dio;
  final MockNoticeAdapter adapter;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
      );
      final raw = (response.data?['notices'] as List<dynamic>?) ?? const [];
      return raw.cast<Map<String, dynamic>>().map(Notice.fromJson).toList();
    } on DioException catch (error) {
      throw _mapError(error);
    } catch (_) {
      throw const NoticeFailure(NoticeFailureKind.unknown);
    }
  }

  @override
  Future<void> markAsRead(String id) => _setRead(id, '/notices/$id/read');

  @override
  Future<void> markAsUnread(String id) => _setRead(id, '/notices/$id/unread');

  Future<void> _setRead(String id, String path) async {
    try {
      await dio.post<Map<String, dynamic>>(path);
    } on DioException catch (error) {
      throw _mapError(error);
    } catch (_) {
      throw const NoticeFailure(NoticeFailureKind.unknown);
    }
  }

  @override
  Future<int> markAllAsRead() async {
    try {
      final response = await dio.post<Map<String, dynamic>>('/notices/read-all');
      return (response.data?['updated'] as num?)?.toInt() ?? 0;
    } on DioException catch (error) {
      throw _mapError(error);
    } catch (_) {
      throw const NoticeFailure(NoticeFailureKind.unknown);
    }
  }

  @override
  Future<void> clearPersistedReadState() => adapter.resetReadState();

  NoticeFailure _mapError(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => const NoticeFailure(NoticeFailureKind.network),
      DioExceptionType.badResponse => const NoticeFailure(NoticeFailureKind.server),
      _ => const NoticeFailure(NoticeFailureKind.unknown),
    };
  }
}
