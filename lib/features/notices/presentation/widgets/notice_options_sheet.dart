import 'package:assignment/core/app_providers.dart';
import 'package:assignment/core/theme/app_colors.dart';
import 'package:assignment/core/theme/app_motion.dart';
import 'package:assignment/core/widgets/animated_swap_text.dart';
import 'package:assignment/features/notices/presentation/notices_view_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';

class NoticeOptionsSheet extends ConsumerWidget {
  const NoticeOptionsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const NoticeOptionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isBangla = context.locale.languageCode == 'bn';
    final isDark = ref.watch(themeModeControllerProvider) == ThemeMode.dark;
    final themeController = ref.read(themeModeControllerProvider.notifier);
    final debugFlags = ref.watch(mockDebugProvider);
    final debugController = ref.read(mockDebugProvider.notifier);

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      clipBehavior: Clip.antiAlias,
      animationDuration: context.motion(AppMotion.slow),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(AppSpacing.s16, 0, AppSpacing.s16, AppSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36.w,
                  height: 4.h,
                  margin: EdgeInsets.only(top: AppSpacing.s12, bottom: AppSpacing.s16),
                  decoration: BoxDecoration(color: colors.outlineVariant, borderRadius: BorderRadius.circular(2.r)),
                ),
              ),
              AnimatedSwapText('options.title'.tr(), style: textTheme.titleMedium),
              AppSpacing.v16,
              _SectionLabel(text: 'options.language'.tr()),
              AppSpacing.v8,
              _SlidingSegmentToggle(
                selectedIndex: isBangla ? 1 : 0,
                first: _SegmentItem(
                  label: 'options.english'.tr(),
                  icon: Icons.language_rounded,
                  onTap: () => context.setLocale(const Locale('en')),
                ),
                second: _SegmentItem(
                  label: 'options.bangla'.tr(),
                  icon: Icons.translate_rounded,
                  onTap: () => context.setLocale(const Locale('bn')),
                ),
              ),
              AppSpacing.v16,
              _SectionLabel(text: 'options.appearance'.tr()),
              AppSpacing.v8,
              _SlidingSegmentToggle(
                selectedIndex: isDark ? 1 : 0,
                first: _SegmentItem(
                  label: 'options.light_mode'.tr(),
                  icon: Icons.light_mode_rounded,
                  onTap: () => themeController.setThemeMode(ThemeMode.light),
                ),
                second: _SegmentItem(
                  label: 'options.dark_mode'.tr(),
                  icon: Icons.dark_mode_rounded,
                  onTap: () => themeController.setThemeMode(ThemeMode.dark),
                ),
              ),
              AppSpacing.v16,
              const Divider(height: 1),
              AppSpacing.v12,
              _SectionLabel(text: 'options.debug_title'.tr()),
              _DebugSwitch(
                label: 'options.fail_next_load'.tr(),
                value: debugFlags.failNextLoad,
                onChanged: (_) => debugController.toggleFailNextLoad(),
              ),
              _DebugSwitch(
                label: 'options.fail_next_save'.tr(),
                value: debugFlags.failNextSave,
                onChanged: (_) => debugController.toggleFailNextSave(),
              ),
              _DebugSwitch(
                label: 'options.force_empty'.tr(),
                value: debugFlags.forceEmpty,
                onChanged: (_) {
                  debugController.toggleForceEmpty();
                  ref.read(noticesViewModelProvider.notifier).retryLoad();
                },
              ),
              AppSpacing.v4,
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  ref.read(noticesViewModelProvider.notifier).resetLocalReadState();
                },
                style: TextButton.styleFrom(foregroundColor: colors.primary, padding: EdgeInsets.zero),
                child: AnimatedSwapText('options.reset_read_state'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwapText(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600));
  }
}

class _DebugSwitch extends StatelessWidget {
  const _DebugSwitch({required this.label, required this.value, required this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      dense: true,
      activeTrackColor: colors.primary,
      title: AnimatedSwapText(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurface)),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _SegmentItem {
  const _SegmentItem({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}

class _SlidingSegmentToggle extends StatelessWidget {
  const _SlidingSegmentToggle({required this.selectedIndex, required this.first, required this.second});

  final int selectedIndex;
  final _SegmentItem first;
  final _SegmentItem second;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: selectedIndex == 0 ? Alignment.centerLeft : Alignment.centerRight,
              duration: context.motion(AppMotion.medium),
              curve: AppMotion.emphasized,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1.0,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(9.r)),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _SegmentButton(item: first, isSelected: selectedIndex == 0),
              ),
              Expanded(
                child: _SegmentButton(item: second, isSelected: selectedIndex == 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({required this.item, required this.isSelected});

  final _SegmentItem item;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = isSelected ? colors.onPrimary : colors.onSurface;
    final textStyle =
        Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500) ??
        const TextStyle();

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        item.onTap();
      },
      borderRadius: BorderRadius.circular(9.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(item.icon, size: 16.sp, color: foreground),
            AppSpacing.h4,
            Flexible(
              child: AnimatedDefaultTextStyle(
                duration: context.motion(AppMotion.fast),
                curve: AppMotion.enter,
                style: textStyle,
                child: AnimatedSwapText(item.label, alignment: Alignment.center, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
