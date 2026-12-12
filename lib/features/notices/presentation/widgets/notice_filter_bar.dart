import 'package:assignment/core/theme/app_colors.dart';
import 'package:assignment/core/theme/app_motion.dart';
import 'package:assignment/core/widgets/animated_swap_text.dart';
import 'package:assignment/features/notices/domain/notice.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';

class NoticesHeader extends StatelessWidget {
  const NoticesHeader({
    required this.unreadCount,
    required this.showMarkAll,
    required this.canMarkAll,
    required this.onMarkAllRead,
    required this.onOpenOptions,
    super.key,
  });

  final int unreadCount;
  final bool showMarkAll;
  final bool canMarkAll;
  final VoidCallback onMarkAllRead;
  final VoidCallback onOpenOptions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final markAllStyle =
        textTheme.labelLarge?.copyWith(color: canMarkAll ? colors.primary : colors.outline) ?? const TextStyle();

    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpacing.s16, AppSpacing.s12, AppSpacing.s8, AppSpacing.s12),
      child: Row(
        children: [
          Flexible(
            child: AnimatedSwapText(
              'notices_title'.tr(),
              overflow: TextOverflow.ellipsis,
              style: textTheme.headlineSmall,
            ),
          ),
          _AnimatedCountBadgeSlot(
            visible: unreadCount > 0,
            leadingGap: AppSpacing.s8,
            count: unreadCount,
            backgroundColor: colors.primaryContainer,
            textColor: colors.primary,
          ),
          const Spacer(),
          AnimatedSwitcher(
            duration: context.motion(AppMotion.fast),
            switchInCurve: AppMotion.enter,
            switchOutCurve: AppMotion.exit,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: Tween<double>(begin: 0.94, end: 1.0).animate(animation), child: child),
            ),
            child: showMarkAll
                ? TextButton(
                    key: const ValueKey('mark_all'),
                    onPressed: canMarkAll ? onMarkAllRead : null,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      minimumSize: Size.zero,
                    ),
                    child: AnimatedDefaultTextStyle(
                      duration: context.motion(AppMotion.fast),
                      curve: AppMotion.enter,
                      style: markAllStyle,
                      child: AnimatedSwapText('mark_all_read'.tr()),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('no_mark_all')),
          ),
          IconButton(
            onPressed: onOpenOptions,
            tooltip: 'semantics.options_button'.tr(),
            icon: Icon(Icons.tune_rounded, size: 20.sp, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({required this.activeFilter, required this.unreadCount, required this.onSelect, super.key});

  final NoticeFilter activeFilter;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: NoticeFilter.values.map((filter) => _buildChip(context, filter)).toList(),
    );
  }

  Widget _buildChip(BuildContext context, NoticeFilter filter) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isSelected = filter == activeFilter;
    final labelColor = isSelected ? colors.onPrimary : colors.onSurfaceVariant;
    final labelStyle =
        textTheme.labelMedium?.copyWith(
          color: labelColor,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ) ??
        const TextStyle();

    return AnimatedScale(
      scale: isSelected ? 1.03 : 1.0,
      duration: context.motion(AppMotion.fast),
      curve: AppMotion.enter,
      child: Material(
        color: isSelected ? colors.primary : Colors.transparent,
        animationDuration: context.motion(AppMotion.fast),
        shape: StadiumBorder(side: BorderSide(color: isSelected ? colors.primary : colors.outlineVariant)),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onSelect(filter);
          },
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedDefaultTextStyle(
                  duration: context.motion(AppMotion.fast),
                  curve: AppMotion.enter,
                  style: labelStyle,
                  child: AnimatedSwapText('filter.${filter.name}'.tr(), alignment: Alignment.center),
                ),
                if (filter == NoticeFilter.unread)
                  _AnimatedCountBadgeSlot(
                    visible: unreadCount > 0,
                    leadingGap: 4.w,
                    count: unreadCount,
                    backgroundColor: isSelected ? colors.onPrimary.withValues(alpha: 0.22) : colors.primaryContainer,
                    textColor: isSelected ? colors.onPrimary : colors.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedCountBadgeSlot extends StatelessWidget {
  const _AnimatedCountBadgeSlot({
    required this.visible,
    required this.leadingGap,
    required this.count,
    required this.backgroundColor,
    required this.textColor,
  });

  final bool visible;
  final double leadingGap;
  final int count;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final child = visible
        ? Padding(
            key: const ValueKey('visible'),
            padding: EdgeInsets.only(left: leadingGap),
            child: _CountBadge(count: count, backgroundColor: backgroundColor, textColor: textColor),
          )
        : const SizedBox.shrink(key: ValueKey('hidden'));

    if (context.reduceMotion) return child;

    return AnimatedSize(
      duration: context.motion(AppMotion.fast),
      curve: AppMotion.enter,
      child: AnimatedSwitcher(
        duration: context.motion(AppMotion.fast),
        switchInCurve: AppMotion.enter,
        switchOutCurve: AppMotion.exit,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: child,
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.backgroundColor, required this.textColor});

  final int count;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: context.motion(AppMotion.fast),
      curve: AppMotion.enter,
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
      decoration: BoxDecoration(color: backgroundColor, borderRadius: BorderRadius.circular(10.r)),
      child: RollingCount(
        count: count,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(fontSize: 11.sp, fontWeight: FontWeight.w700, color: textColor),
      ),
    );
  }
}
