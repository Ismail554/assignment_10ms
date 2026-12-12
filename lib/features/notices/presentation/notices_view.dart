import 'package:assignment/core/theme/app_colors.dart';
import 'package:assignment/core/theme/app_motion.dart';
import 'package:assignment/core/widgets/staggered_slide_fade.dart';
import 'package:assignment/features/notices/domain/notice.dart';
import 'package:assignment/features/notices/presentation/notices_view_model.dart';
import 'package:assignment/features/notices/presentation/widgets/animated_notice_list.dart';
import 'package:assignment/features/notices/presentation/widgets/notice_card.dart';
import 'package:assignment/features/notices/presentation/widgets/notice_filter_bar.dart';
import 'package:assignment/features/notices/presentation/widgets/notice_options_sheet.dart';
import 'package:assignment/features/notices/presentation/widgets/notice_states.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';

enum _NoticesLoadPhase { loading, error, emptyAll, content }

class NoticesView extends ConsumerWidget {
  const NoticesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(noticesViewModelProvider.notifier);

    ref.listen<AsyncValue<NoticesState>>(noticesViewModelProvider, (previous, next) {
      final action = next.value?.rollbackAction;
      if (action == null || action.id == previous?.value?.rollbackAction?.id) return;
      viewModel.clearRollbackAction();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(_buildRollbackSnackBar(context, action, viewModel));
    });

    final phase = ref.watch(
      noticesViewModelProvider.select((asyncState) {
        return switch (asyncState) {
          AsyncLoading() => _NoticesLoadPhase.loading,
          AsyncError() => _NoticesLoadPhase.error,
          AsyncData(:final value) => value.notices.isEmpty ? _NoticesLoadPhase.emptyAll : _NoticesLoadPhase.content,
        };
      }),
    );

    final reduceMotion = context.reduceMotion;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _NoticesHeaderSection(),
            Expanded(
              child: AnimatedSwitcher(
                duration: context.motion(AppMotion.medium),
                switchInCurve: AppMotion.enter,
                switchOutCurve: AppMotion.exit,
                transitionBuilder: (child, animation) {
                  if (reduceMotion) return child;
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(animation),
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.985, end: 1.0).animate(animation),
                        child: child,
                      ),
                    ),
                  );
                },
                child: switch (phase) {
                  _NoticesLoadPhase.loading => const KeyedSubtree(
                    key: ValueKey('loading'),
                    child: NoticeSkeletonList(),
                  ),
                  _NoticesLoadPhase.error => KeyedSubtree(
                    key: const ValueKey('error'),
                    child: _wrapRefresh(
                      context,
                      viewModel.refresh,
                      NoticeStateView.error(onRetry: viewModel.retryLoad),
                    ),
                  ),
                  _NoticesLoadPhase.emptyAll => KeyedSubtree(
                    key: const ValueKey('empty_all'),
                    child: _wrapRefresh(
                      context,
                      viewModel.refresh,
                      NoticeStateView.empty(title: 'empty.all_title'.tr(), subtitle: 'empty.all_subtitle'.tr()),
                    ),
                  ),
                  _NoticesLoadPhase.content => const KeyedSubtree(
                    key: ValueKey('content'),
                    child: _NoticesContentSection(),
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  SnackBar _buildRollbackSnackBar(BuildContext context, RollbackAction action, NoticesViewModel viewModel) {
    final colors = Theme.of(context).colorScheme;
    final key = action.isMarkAll
        ? 'snackbar.mark_all_failed'
        : (action.targetRead ? 'snackbar.mark_read_failed' : 'snackbar.mark_unread_failed');
    return SnackBar(
      margin: EdgeInsets.all(AppSpacing.s16),
      content: Text(key.tr()),
      action: SnackBarAction(
        label: 'snackbar.retry'.tr(),
        textColor: colors.tertiary,
        onPressed: () => action.isMarkAll
            ? viewModel.markAllAsRead()
            : viewModel.setReadState(action.noticeId!, isRead: action.targetRead),
      ),
    );
  }
}

class _NoticesHeaderSection extends ConsumerWidget {
  const _NoticesHeaderSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final viewModel = ref.read(noticesViewModelProvider.notifier);
    final header = ref.watch(
      noticesViewModelProvider.select((asyncState) {
        final data = asyncState.value;
        final unreadCount = data?.unreadCount ?? 0;
        return (
          unreadCount: unreadCount,
          showMarkAll: data != null && data.notices.isNotEmpty,
          canMarkAll: data != null && unreadCount > 0 && !data.isMarkingAllRead && data.savingIds.isEmpty,
          isBusy: data?.isMarkingAllRead ?? false,
        );
      }),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NoticesHeader(
          unreadCount: header.unreadCount,
          showMarkAll: header.showMarkAll,
          canMarkAll: header.canMarkAll,
          onMarkAllRead: viewModel.markAllAsRead,
          onOpenOptions: () => NoticeOptionsSheet.show(context),
        ),
        SizedBox(
          height: 2.h,
          child: AnimatedSwitcher(
            duration: context.motion(AppMotion.fast),
            child: header.isBusy
                ? LinearProgressIndicator(
                    key: const ValueKey('busy'),
                    minHeight: 2.h,
                    color: colors.primary,
                    backgroundColor: colors.primaryContainer,
                  )
                : const SizedBox.shrink(key: ValueKey('idle')),
          ),
        ),
      ],
    );
  }
}

class _NoticeFilterSection extends ConsumerWidget {
  const _NoticeFilterSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(noticesViewModelProvider.notifier);
    final filterState = ref.watch(
      noticesViewModelProvider.select((asyncState) {
        final data = asyncState.value;
        return (activeFilter: data?.activeFilter ?? NoticeFilter.all, unreadCount: data?.unreadCount ?? 0);
      }),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: NoticeFilterBar(
        activeFilter: filterState.activeFilter,
        unreadCount: filterState.unreadCount,
        onSelect: viewModel.setFilter,
      ),
    );
  }
}

class _NoticesContentSection extends ConsumerStatefulWidget {
  const _NoticesContentSection();

  @override
  ConsumerState<_NoticesContentSection> createState() => _NoticesContentSectionState();
}

class _NoticesContentSectionState extends ConsumerState<_NoticesContentSection> {
  int _lastFilterIndex = NoticeFilter.all.index;
  double _slideDirection = 1.0;

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.read(noticesViewModelProvider.notifier);
    final data = ref.watch(
      noticesViewModelProvider.select((asyncState) {
        final state = asyncState.value;
        return (notices: state?.notices ?? const <Notice>[], activeFilter: state?.activeFilter ?? NoticeFilter.all);
      }),
    );

    final activeFilter = data.activeFilter;
    if (activeFilter.index != _lastFilterIndex) {
      _slideDirection = activeFilter.index >= _lastFilterIndex ? 1.0 : -1.0;
      _lastFilterIndex = activeFilter.index;
    }

    final items = _filterNotices(data.notices, activeFilter);
    final isUnreadFilter = activeFilter == NoticeFilter.unread;
    final currentKey = ValueKey(items.isEmpty ? 'empty_${activeFilter.name}' : 'list_${activeFilter.name}');
    final reduceMotion = context.reduceMotion;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _NoticeFilterSection(),
        AppSpacing.v12,
        Expanded(
          child: _wrapRefresh(
            context,
            viewModel.refresh,
            AnimatedSwitcher(
              duration: context.motion(AppMotion.medium),
              switchInCurve: AppMotion.enter,
              switchOutCurve: AppMotion.exit,
              transitionBuilder: (child, animation) {
                if (reduceMotion) return child;
                final isIncoming = child.key == currentKey;
                final sign = isIncoming ? _slideDirection : -_slideDirection;
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: Offset(sign * 0.06, 0), end: Offset.zero).animate(animation),
                    child: child,
                  ),
                );
              },
              child: items.isEmpty
                  ? KeyedSubtree(
                      key: currentKey,
                      child: NoticeStateView.empty(
                        title: (isUnreadFilter ? 'empty.unread_title' : 'empty.category_title').tr(),
                        subtitle: (isUnreadFilter ? 'empty.unread_subtitle' : 'empty.category_subtitle').tr(),
                      ),
                    )
                  : KeyedSubtree(
                      key: currentKey,
                      child: AnimatedNoticeList(
                        notices: items,
                        itemBuilder: (context, notice, index) => _NoticeListItem(
                          key: ValueKey('item_${notice.id}'),
                          noticeId: notice.id,
                          index: index,
                          onSwipeToggle: (current) => _handleSwipeToggle(context, current, viewModel),
                        ),
                        removedItemBuilder: (context, notice) => NoticeCard(
                          notice: notice,
                          isExpanded: false,
                          isSaving: true,
                          onTap: () {},
                          onSwipeToggle: () {},
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  List<Notice> _filterNotices(List<Notice> notices, NoticeFilter filter) {
    return switch (filter) {
      NoticeFilter.all => notices,
      NoticeFilter.unread => notices.where((notice) => !notice.isRead).toList(),
      NoticeFilter.exams => notices.where((notice) => notice.category == NoticeCategory.exams).toList(),
      NoticeFilter.classes => notices.where((notice) => notice.category == NoticeCategory.classes).toList(),
      NoticeFilter.general => notices.where((notice) => notice.category == NoticeCategory.general).toList(),
    };
  }

  void _handleSwipeToggle(BuildContext context, Notice notice, NoticesViewModel viewModel) {
    final nextIsRead = !notice.isRead;
    final colors = Theme.of(context).colorScheme;
    // Show undo first so a fast save failure cleanly replaces it with the rollback Retry snackbar.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          margin: EdgeInsets.all(AppSpacing.s16),
          content: Text((nextIsRead ? 'snackbar.marked_read' : 'snackbar.marked_unread').tr()),
          action: SnackBarAction(
            label: 'snackbar.undo'.tr(),
            textColor: colors.tertiary,
            onPressed: () => viewModel.setReadState(notice.id, isRead: !nextIsRead),
          ),
        ),
      );
    viewModel.setReadState(notice.id, isRead: nextIsRead);
  }
}

class _NoticeListItem extends ConsumerWidget {
  const _NoticeListItem({required this.noticeId, required this.index, required this.onSwipeToggle, super.key});

  final String noticeId;
  final int index;
  final ValueChanged<Notice> onSwipeToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(noticesViewModelProvider.notifier);
    final item = ref.watch(
      noticesViewModelProvider.select((asyncState) {
        final state = asyncState.value;
        if (state == null) return null;
        Notice? found;
        for (final notice in state.notices) {
          if (notice.id == noticeId) {
            found = notice;
            break;
          }
        }
        if (found == null) return null;
        return (
          notice: found,
          isExpanded: state.expandedNoticeId == noticeId,
          isSaving: state.isMarkingAllRead || state.savingIds.contains(noticeId),
        );
      }),
    );

    if (item == null) return const SizedBox.shrink();

    return StaggeredSlideFade(
      key: ValueKey('stagger_$noticeId'),
      index: index,
      child: NoticeCard(
        key: ValueKey(noticeId),
        notice: item.notice,
        isExpanded: item.isExpanded,
        isSaving: item.isSaving,
        onTap: () => viewModel.toggleNotice(item.notice),
        onSwipeToggle: () => onSwipeToggle(item.notice),
      ),
    );
  }
}

Widget _wrapRefresh(BuildContext context, Future<void> Function() onRefresh, Widget child) {
  return RefreshIndicator(color: Theme.of(context).colorScheme.primary, onRefresh: onRefresh, child: child);
}
