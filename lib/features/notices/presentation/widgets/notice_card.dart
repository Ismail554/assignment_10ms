import 'package:assignment/core/theme/app_colors.dart';
import 'package:assignment/core/theme/app_motion.dart';
import 'package:assignment/core/utils/locale_digits.dart';
import 'package:assignment/features/notices/domain/notice.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';

class NoticeCard extends StatefulWidget {
  const NoticeCard({
    required this.notice,
    required this.isExpanded,
    required this.isSaving,
    required this.onTap,
    required this.onSwipeToggle,
    super.key,
  });

  static const _categoryIcons = {
    NoticeCategory.exams: Icons.campaign_rounded,
    NoticeCategory.classes: Icons.videocam_rounded,
    NoticeCategory.general: Icons.description_rounded,
  };

  final Notice notice;
  final bool isExpanded;
  final bool isSaving;
  final VoidCallback onTap;
  final VoidCallback onSwipeToggle;

  @override
  State<NoticeCard> createState() => _NoticeCardState();
}

class _NoticeCardState extends State<NoticeCard> with SingleTickerProviderStateMixin {
  late final AnimationController _expandController = AnimationController(
    vsync: this,
    duration: AppMotion.medium,
    value: widget.isExpanded ? 1.0 : 0.0,
  );
  late final CurvedAnimation _expandCurve = CurvedAnimation(
    parent: _expandController,
    curve: AppMotion.emphasized,
    reverseCurve: AppMotion.exit,
  );
  late final Animation<double> _chevronTurns = Tween<double>(begin: 0.0, end: 0.5).animate(_expandCurve);

  bool _isPressed = false;

  @override
  void didUpdateWidget(NoticeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (context.reduceMotion) {
        _expandController.value = widget.isExpanded ? 1.0 : 0.0;
      } else if (widget.isExpanded) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _expandCurve.dispose();
    _expandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = context.locale.languageCode;
    final isUnread = !widget.notice.isRead;
    final title = widget.notice.titleForLocale(languageCode);
    final borderShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14.r),
      side: BorderSide(color: isUnread ? colors.outlineVariant : colors.outlineVariant.withValues(alpha: 0.6)),
    );
    final titleStyle =
        textTheme.titleMedium?.copyWith(
          fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
          color: isUnread ? colors.onSurface : colors.outline,
        ) ??
        const TextStyle();

    return RepaintBoundary(
      child: Semantics(
        button: true,
        hint: 'semantics.swipe_hint'.tr(),
        label: '${(isUnread ? 'semantics.unread_notice' : 'semantics.read_notice').tr()}: $title',
        child: Dismissible(
          key: ValueKey('swipe_${widget.notice.id}'),
          direction: widget.isSaving ? DismissDirection.none : DismissDirection.horizontal,
          dismissThresholds: const {DismissDirection.startToEnd: 0.28, DismissDirection.endToStart: 0.28},
          movementDuration: context.motion(AppMotion.medium),
          confirmDismiss: (_) async {
            HapticFeedback.lightImpact();
            widget.onSwipeToggle();
            return false;
          },
          background: _SwipeBackground(isUnread: isUnread, alignment: Alignment.centerLeft),
          secondaryBackground: _SwipeBackground(isUnread: isUnread, alignment: Alignment.centerRight),
          child: AnimatedScale(
            scale: _isPressed ? 0.985 : 1.0,
            duration: context.motion(AppMotion.fast),
            curve: AppMotion.enter,
            child: Material(
              color: isUnread ? colors.surface : colors.surfaceContainerLow,
              shape: borderShape,
              animationDuration: context.motion(AppMotion.medium),
              child: InkWell(
                onTap: widget.isSaving ? null : widget.onTap,
                onHighlightChanged: (highlighted) {
                  if (_isPressed != highlighted) setState(() => _isPressed = highlighted);
                },
                splashFactory: NoSplash.splashFactory,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                customBorder: borderShape,
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AnimatedOpacity(
                            duration: context.motion(AppMotion.medium),
                            opacity: isUnread ? 1.0 : 0.45,
                            child: SizedBox(
                              width: 40.w,
                              height: 40.w,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Icon(
                                  NoticeCard._categoryIcons[widget.notice.category],
                                  size: 20.sp,
                                  color: isUnread ? colors.primary : colors.outline,
                                ),
                              ),
                            ),
                          ),
                          AppSpacing.h12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration: context.motion(AppMotion.medium),
                                  curve: AppMotion.enter,
                                  style: titleStyle,
                                  child: Text(title),
                                ),
                                AppSpacing.v4,
                                Text(
                                  '${_formatTime(widget.notice.publishedAt, languageCode)} · ${'category.${widget.notice.category.name}'.tr()}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: isUnread ? colors.onSurfaceVariant : colors.outline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppSpacing.h8,
                          AnimatedSwitcher(
                            duration: context.motion(AppMotion.fast),
                            switchInCurve: AppMotion.enter,
                            switchOutCurve: AppMotion.exit,
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: ScaleTransition(scale: anim, child: child),
                            ),
                            child: isUnread
                                ? Padding(
                                    key: const ValueKey('new'),
                                    padding: EdgeInsets.only(right: 4.w),
                                    child: Text(
                                      'new_badge'.tr(),
                                      style: textTheme.labelMedium?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(key: ValueKey('read')),
                          ),
                          RotationTransition(
                            turns: _chevronTurns,
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18.sp,
                              color: isUnread ? colors.onSurfaceVariant : colors.outline,
                            ),
                          ),
                        ],
                      ),
                      AnimatedBuilder(
                        animation: _expandController,
                        builder: (context, child) {
                          if (_expandController.isDismissed && !widget.isExpanded) {
                            return const SizedBox.shrink();
                          }
                          return FadeTransition(
                            opacity: _expandCurve,
                            child: SizeTransition(
                              sizeFactor: _expandCurve,
                              alignment: Alignment.topCenter,
                              child: child,
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppSpacing.v12,
                            const Divider(height: 1),
                            AppSpacing.v10,
                            Text(
                              widget.notice.bodyForLocale(languageCode),
                              style: textTheme.bodyMedium?.copyWith(color: colors.onSurface),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(String raw, String languageCode) {
    final parts = raw.split(':');
    if (parts.length < 2) return localizeDigits(raw, languageCode);
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return localizeDigits(raw, languageCode);
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final period = (hour >= 12 ? 'time.pm' : 'time.am').tr();
    final formatted = '$displayHour:${minute.toString().padLeft(2, '0')}';
    return '${localizeDigits(formatted, languageCode)} $period';
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.isUnread, required this.alignment});

  final bool isUnread;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final foreground = isUnread ? colors.primary : colors.onSurfaceVariant;
    final icon = Icon(
      isUnread ? Icons.mark_email_read_rounded : Icons.mark_email_unread_rounded,
      color: foreground,
      size: 20.sp,
    );
    final label = Text(
      (isUnread ? 'swipe.mark_read' : 'swipe.mark_unread').tr(),
      style: textTheme.labelMedium?.copyWith(color: foreground, fontWeight: FontWeight.w700),
    );

    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      decoration: BoxDecoration(
        color: isUnread ? colors.primaryContainer : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: alignment == Alignment.centerLeft ? [icon, AppSpacing.h8, label] : [label, AppSpacing.h8, icon],
      ),
    );
  }
}
