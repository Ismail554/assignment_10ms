import 'package:assignment/core/theme/app_colors.dart';
import 'package:assignment/core/theme/app_motion.dart';
import 'package:assignment/core/widgets/animated_swap_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';

class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key});

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduceMotion = context.reduceMotion;
    final baseColor = colors.surfaceContainerHighest;
    final chipWidths = [48.w, 72.w, 64.w, 68.w, 70.w];

    final skeletonTree = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: chipWidths
                .map((width) => _SkeletonBox(color: baseColor, width: width, height: 30.h, radius: 16.r))
                .toList(),
          ),
        ),
        AppSpacing.v12,
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(AppSpacing.s16, 0, AppSpacing.s16, AppSpacing.s24),
            itemCount: 5,
            separatorBuilder: (context, index) => AppSpacing.v10,
            itemBuilder: (context, index) => Container(
              padding: EdgeInsets.all(AppSpacing.s12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
              ),
              child: Row(
                children: [
                  _SkeletonBox(color: baseColor, width: 40.w, height: 40.w, radius: 10.r),
                  AppSpacing.h12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SkeletonBox(color: baseColor, width: double.infinity, height: 13.h, radius: 6.r),
                        AppSpacing.v8,
                        FractionallySizedBox(
                          widthFactor: 0.55,
                          child: _SkeletonBox(color: baseColor, width: double.infinity, height: 11.h, radius: 6.r),
                        ),
                      ],
                    ),
                  ),
                  if (index == 0 || index == 2) ...[
                    AppSpacing.h8,
                    _SkeletonBox(color: baseColor, width: 28.w, height: 11.h, radius: 5.r),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );

    if (reduceMotion) return skeletonTree;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: skeletonTree,
        builder: (context, child) {
          final slide = _controller.value * 2.4 - 1.2;
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment(slide - 0.7, -0.3),
              end: Alignment(slide + 0.7, 0.3),
              colors: [Colors.transparent, colors.surfaceContainerHigh.withValues(alpha: 0.9), Colors.transparent],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds),
            child: child,
          );
        },
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({required this.color, required this.width, required this.height, required this.radius});

  final Color color;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
    );
  }
}

class NoticeStateView extends StatelessWidget {
  const NoticeStateView.empty({required String this.title, required String this.subtitle, super.key})
    : isError = false,
      onRetry = null;

  const NoticeStateView.error({required this.onRetry, super.key}) : isError = true, title = null, subtitle = null;

  final String? title;
  final String? subtitle;
  final bool isError;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.s24),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: context.motion(AppMotion.medium),
            curve: AppMotion.enter,
            builder: (context, value, child) => Transform.translate(
              offset: Offset(0, (1 - value) * 12.h),
              child: Transform.scale(
                scale: 0.95 + (0.05 * value),
                child: Opacity(opacity: value, child: child),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 36.w,
                  backgroundColor: isError ? colors.errorContainer : colors.primaryContainer,
                  child: Icon(
                    isError ? Icons.warning_amber_rounded : Icons.campaign_rounded,
                    size: 32.sp,
                    color: isError ? colors.error : colors.primary,
                  ),
                ),
                AppSpacing.v16,
                AnimatedSwapText(
                  title ?? 'error.title'.tr(),
                  textAlign: TextAlign.center,
                  alignment: Alignment.center,
                  style: textTheme.titleMedium?.copyWith(fontSize: 16.sp),
                ),
                AppSpacing.v8,
                SizedBox(
                  width: 260.w,
                  child: AnimatedSwapText(
                    subtitle ?? 'error.subtitle'.tr(),
                    textAlign: TextAlign.center,
                    alignment: Alignment.center,
                    style: textTheme.bodyMedium,
                  ),
                ),
                if (isError && onRetry != null) ...[
                  AppSpacing.v16,
                  FilledButton(
                    onPressed: onRetry,
                    child: AnimatedSwapText('error.retry'.tr(), alignment: Alignment.center),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
