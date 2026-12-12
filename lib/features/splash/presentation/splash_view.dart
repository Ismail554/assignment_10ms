import 'dart:async';
import 'dart:math' as math;

import 'package:assignment/core/theme/app_colors.dart';
import 'package:assignment/core/theme/app_motion.dart';
import 'package:assignment/features/splash/presentation/widgets/animated_ms_logo.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SplashView extends StatefulWidget {
  const SplashView({required this.duration, super.key});

  final Duration duration;

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with SingleTickerProviderStateMixin {
  static const _auraCurve = Interval(0.0, 0.55, curve: AppMotion.enter);
  static const _barCurve = Interval(0.38, 0.66, curve: AppMotion.emphasized);
  static const _titleCurve = Interval(0.42, 0.72, curve: AppMotion.enter);

  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.duration);
  late final CurvedAnimation _logoProgress = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.85));
  Timer? _holdTimer;
  bool _started = false;
  bool _navigated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (context.reduceMotion) {
      _controller.value = 1.0;
      _holdTimer = Timer(Duration(milliseconds: math.min(widget.duration.inMilliseconds, 250)), _goToNotices);
      return;
    }

    if (widget.duration <= Duration.zero) {
      _controller.value = 1.0;
      _holdTimer = Timer(Duration.zero, _goToNotices);
      return;
    }

    _controller
      ..addStatusListener(_onStatusChanged)
      ..forward();
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) _goToNotices();
  }

  void _goToNotices() {
    if (!mounted || _navigated) return;
    _navigated = true;
    context.go('/notices');
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _logoProgress.dispose();
    _controller
      ..removeStatusListener(_onStatusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    final auraAnim = _controller.drive(CurveTween(curve: _auraCurve));
    final titleAnim = _controller.drive(CurveTween(curve: _titleCurve));

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              RepaintBoundary(
                child: FadeTransition(
                  opacity: auraAnim,
                  child: ScaleTransition(
                    scale: auraAnim.drive(Tween<double>(begin: 0.72, end: 1.0)),
                    child: Container(
                      width: 280.w,
                      height: 280.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            colors.primaryContainer.withValues(alpha: isDark ? 0.28 : 0.65),
                            colors.primaryContainer.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedMsLogo(progress: _logoProgress, width: 224.w),
                  AppSpacing.v16,
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final barT = _barCurve.transform(_controller.value).clamp(0.0, 1.0);
                      return Container(
                        width: 44.w * barT,
                        height: 3.h,
                        decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(2.r)),
                      );
                    },
                  ),
                  AppSpacing.v12,
                  FadeTransition(
                    opacity: titleAnim,
                    child: SlideTransition(
                      position: titleAnim.drive(Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)),
                      child: Text(
                        'app_title'.tr(),
                        style: textTheme.titleMedium?.copyWith(color: colors.onSurfaceVariant, letterSpacing: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
