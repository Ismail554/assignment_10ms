import 'package:assignment/features/notices/domain/notice.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_view_model.freezed.dart';
part 'notices_view_model.g.dart';

class RollbackAction {
  const RollbackAction({required this.id, required this.isMarkAll, this.noticeId, this.targetRead = true});

  final int id;
  final bool isMarkAll;
  final String? noticeId;

  /// The read state the failed save tried to apply (used by Retry).
  final bool targetRead;
}

@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    required List<Notice> notices,
    @Default(NoticeFilter.all) NoticeFilter activeFilter,
    String? expandedNoticeId,
    @Default(<String>{}) Set<String> savingIds,
    @Default(false) bool isMarkingAllRead,
    RollbackAction? rollbackAction,
  }) = _NoticesState;

  int get unreadCount => notices.where((notice) => !notice.isRead).length;

  List<Notice> get filteredNotices => switch (activeFilter) {
    NoticeFilter.all => notices,
    NoticeFilter.unread => notices.where((notice) => !notice.isRead).toList(),
    NoticeFilter.exams => notices.where((notice) => notice.category == NoticeCategory.exams).toList(),
    NoticeFilter.classes => notices.where((notice) => notice.category == NoticeCategory.classes).toList(),
    NoticeFilter.general => notices.where((notice) => notice.category == NoticeCategory.general).toList(),
  };
}

@riverpod
class NoticesViewModel extends _$NoticesViewModel {
  int _rollbackCounter = 0;

  @override
  Future<NoticesState> build() async {
    final notices = await ref.watch(noticeRepositoryProvider).fetchNotices();
    return NoticesState(notices: notices);
  }

  Future<void> refresh() async {
    try {
      final notices = await ref.read(noticeRepositoryProvider).fetchNotices();
      if (!ref.mounted) return;
      final previous = state.value;
      state = AsyncData(
        previous?.copyWith(notices: notices, savingIds: const {}, isMarkingAllRead: false, rollbackAction: null) ??
            NoticesState(notices: notices),
      );
    } on Object catch (error, stackTrace) {
      if (ref.mounted) state = AsyncError(error, stackTrace);
    }
  }

  Future<void> retryLoad() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final notices = await ref.read(noticeRepositoryProvider).fetchNotices();
      return NoticesState(notices: notices);
    });
  }

  void setFilter(NoticeFilter filter) {
    final current = state.value;
    if (current != null && current.activeFilter != filter) {
      state = AsyncData(current.copyWith(activeFilter: filter));
    }
  }

  Future<void> toggleNotice(Notice notice) async {
    final current = state.value;
    if (current == null) return;
    final nextExpandedId = current.expandedNoticeId == notice.id ? null : notice.id;
    state = AsyncData(current.copyWith(expandedNoticeId: nextExpandedId));
    if (!notice.isRead) await markAsRead(notice.id);
  }

  Future<void> markAsRead(String id) => setReadState(id, isRead: true);

  /// Optimistically sets one notice's read flag, rolling back if the save fails.
  /// Ignored while the same notice (or Mark all read) is already saving.
  Future<void> setReadState(String id, {required bool isRead}) async {
    final current = state.value;
    if (current == null || current.isMarkingAllRead || current.savingIds.contains(id)) return;
    if (!current.notices.any((notice) => notice.id == id && notice.isRead != isRead)) return;

    _update((s) => s.copyWith(notices: _setRead(s.notices, id, isRead), savingIds: {...s.savingIds, id}));
    try {
      final repository = ref.read(noticeRepositoryProvider);
      await (isRead ? repository.markAsRead(id) : repository.markAsUnread(id));
      _update((s) => s.copyWith(savingIds: {...s.savingIds}..remove(id)));
    } on Object {
      _update((s) {
        return s.copyWith(
          notices: _setRead(s.notices, id, !isRead),
          expandedNoticeId: isRead && s.expandedNoticeId == id ? null : s.expandedNoticeId,
          savingIds: {...s.savingIds}..remove(id),
          rollbackAction: RollbackAction(id: ++_rollbackCounter, isMarkAll: false, noticeId: id, targetRead: isRead),
        );
      });
    }
  }

  Future<void> markAllAsRead() async {
    final current = state.value;
    if (current == null || current.isMarkingAllRead || current.savingIds.isNotEmpty || current.unreadCount == 0) {
      return;
    }
    final snapshot = current.notices;
    _update((s) => s.copyWith(notices: snapshot.map((n) => n.copyWith(isRead: true)).toList(), isMarkingAllRead: true));
    try {
      await ref.read(noticeRepositoryProvider).markAllAsRead();
      _update((s) => s.copyWith(isMarkingAllRead: false));
    } on Object {
      _update((s) {
        return s.copyWith(
          notices: snapshot,
          isMarkingAllRead: false,
          rollbackAction: RollbackAction(id: ++_rollbackCounter, isMarkAll: true),
        );
      });
    }
  }

  void clearRollbackAction() {
    if (state.value?.rollbackAction != null) _update((s) => s.copyWith(rollbackAction: null));
  }

  Future<void> resetLocalReadState() async {
    await ref.read(noticeRepositoryProvider).clearPersistedReadState();
    await retryLoad();
  }

  void _update(NoticesState Function(NoticesState state) transform) {
    final current = state.value;
    if (ref.mounted && current != null) state = AsyncData(transform(current));
  }

  List<Notice> _setRead(List<Notice> items, String id, bool isRead) {
    return items.map((notice) => notice.id == id ? notice.copyWith(isRead: isRead) : notice).toList();
  }
}
