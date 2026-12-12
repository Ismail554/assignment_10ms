import 'dart:ui' as ui;

import 'package:assignment/core/theme/app_colors.dart';
import 'package:assignment/core/theme/app_motion.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

/// Choreographs the 10 Minute School logo part-by-part from `assets/images/ms_logo.png`:
/// "1" slides up, "0" + red accent pops in with a slight tilt, "10" glides left
/// as "MINUTE SCHOOL" wipes in, and a brief sheen sweeps across the lockup.
class AnimatedMsLogo extends StatelessWidget {
  const AnimatedMsLogo({required this.progress, required this.width, super.key});

  static const double _aspectRatio = 92 / 330;
  static const double _oneEnd = 28 / 330;
  static const double _tenEnd = 105 / 330;

  static const _oneCurve = Interval(0.0, 0.30, curve: AppMotion.enter);
  static const _zeroFadeCurve = Interval(0.08, 0.30, curve: AppMotion.enter);
  static const _zeroSpringCurve = Interval(0.08, 0.42, curve: Curves.easeOutBack);
  static const _lockupCurve = Interval(0.28, 0.62, curve: AppMotion.emphasized);
  static const _wordmarkFadeCurve = Interval(0.32, 0.56, curve: AppMotion.enter);
  static const _wordmarkCurve = Interval(0.32, 0.68, curve: AppMotion.emphasized);
  static const _sheenCurve = Interval(0.62, 0.90, curve: AppMotion.standard);

  final Animation<double> progress;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * _aspectRatio;
    final colors = Theme.of(context).colorScheme;
    final baseImage = _buildLogoImage(context, height);

    final oneAnim = progress.drive(CurveTween(curve: _oneCurve));
    final zeroFadeAnim = progress.drive(CurveTween(curve: _zeroFadeCurve));
    final zeroSpringAnim = progress.drive(CurveTween(curve: _zeroSpringCurve));
    final lockupAnim = progress.drive(CurveTween(curve: _lockupCurve));
    final wordFadeAnim = progress.drive(CurveTween(curve: _wordmarkFadeCurve));
    final wordSlideAnim = progress.drive(CurveTween(curve: _wordmarkCurve));

    final onePart = FadeTransition(
      opacity: oneAnim,
      child: SlideTransition(
        position: oneAnim.drive(Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero)),
        child: ScaleTransition(
          scale: oneAnim.drive(Tween<double>(begin: 0.86, end: 1.0)),
          alignment: const Alignment(-0.92, 0),
          child: ClipRect(
            clipper: const _FractionalRectClipper(left: 0.0, right: _oneEnd),
            child: baseImage,
          ),
        ),
      ),
    );

    final zeroPart = FadeTransition(
      opacity: zeroFadeAnim,
      child: RotationTransition(
        turns: zeroSpringAnim.drive(Tween<double>(begin: -0.013, end: 0.0)),
        alignment: const Alignment(-0.58, 0),
        child: ScaleTransition(
          scale: zeroSpringAnim.drive(Tween<double>(begin: 0.76, end: 1.0)),
          alignment: const Alignment(-0.58, 0),
          child: ClipRect(
            clipper: const _FractionalRectClipper(left: _oneEnd, right: _tenEnd),
            child: baseImage,
          ),
        ),
      ),
    );

    final emblemLockup = SlideTransition(
      position: lockupAnim.drive(Tween<Offset>(begin: const Offset(0.34, 0), end: Offset.zero)),
      child: Stack(children: [onePart, zeroPart]),
    );

    final wordmarkPart = FadeTransition(
      opacity: wordFadeAnim,
      child: SlideTransition(
        position: wordSlideAnim.drive(Tween<Offset>(begin: const Offset(-0.06, 0), end: Offset.zero)),
        child: AnimatedBuilder(
          animation: progress,
          child: baseImage,
          builder: (context, child) {
            final wordT = _wordmarkCurve.transform(progress.value.clamp(0.0, 1.0)).clamp(0.0, 1.0);
            return ClipRect(
              clipper: _FractionalRectClipper(left: _tenEnd, right: ui.lerpDouble(_tenEnd, 1.0, wordT)!),
              child: child,
            );
          },
        ),
      ),
    );

    final assembled = Stack(children: [emblemLockup, wordmarkPart]);

    return RepaintBoundary(
      child: Semantics(
        image: true,
        label: 'semantics.brand_logo'.tr(),
        child: SizedBox(
          width: width,
          height: height,
          child: AnimatedBuilder(
            animation: progress,
            child: assembled,
            builder: (context, child) {
              final sheenT = _sheenCurve.transform(progress.value.clamp(0.0, 1.0)).clamp(0.0, 1.0);
              if (sheenT > 0 && sheenT < 1) {
                final slide = sheenT * 3.0 - 1.5;
                return ShaderMask(
                  blendMode: BlendMode.srcATop,
                  shaderCallback: (bounds) => LinearGradient(
                    begin: Alignment(slide - 0.6, -0.4),
                    end: Alignment(slide + 0.6, 0.4),
                    colors: [Colors.transparent, colors.onPrimary.withValues(alpha: 0.38), Colors.transparent],
                    stops: const [0.0, 0.5, 1.0],
                  ).createShader(bounds),
                  child: child,
                );
              }
              return child!;
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLogoImage(BuildContext context, double height) {
    final image = Image.asset(
      'assets/images/ms_logo.png',
      width: width,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
    if (Theme.of(context).brightness == Brightness.dark) {
      return ColorFiltered(colorFilter: AppColors.darkLogoFilter, child: image);
    }
    return image;
  }
}

class _FractionalRectClipper extends CustomClipper<Rect> {
  const _FractionalRectClipper({required this.left, required this.right});

  final double left;
  final double right;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(size.width * left, 0, size.width * right, size.height);

  @override
  bool shouldReclip(_FractionalRectClipper oldClipper) => oldClipper.left != left || oldClipper.right != right;
}
