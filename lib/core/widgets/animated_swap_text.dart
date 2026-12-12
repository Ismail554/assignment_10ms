import 'package:assignment/core/theme/app_motion.dart';
import 'package:assignment/core/utils/locale_digits.dart';
import 'package:material_ui/material_ui.dart';

/// A [Text] that cross-fades (with a tiny vertical drift) whenever its string
/// changes, e.g. on a language switch. Layout stays stable because old and new
/// text share the same top-start alignment.
class AnimatedSwapText extends StatelessWidget {
  const AnimatedSwapText(
    this.text, {
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.alignment = AlignmentDirectional.centerStart,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: context.motion(AppMotion.medium),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exit,
      layoutBuilder: (current, previous) => Stack(alignment: alignment, children: [...previous, ?current]),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      child: Text(
        text,
        key: ValueKey(text),
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}

/// Count that rolls up or down when the number changes.
class RollingCount extends StatefulWidget {
  const RollingCount({required this.count, this.style, super.key});

  final int count;
  final TextStyle? style;

  @override
  State<RollingCount> createState() => _RollingCountState();
}

class _RollingCountState extends State<RollingCount> {
  late int _previous = widget.count;

  @override
  void didUpdateWidget(RollingCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) _previous = oldWidget.count;
  }

  @override
  Widget build(BuildContext context) {
    final goingDown = widget.count < _previous;
    return AnimatedSwitcher(
      duration: context.motion(AppMotion.medium),
      switchInCurve: AppMotion.enter,
      switchOutCurve: AppMotion.exit,
      transitionBuilder: (child, animation) {
        final isIncoming = child.key == ValueKey(widget.count);
        final direction = goingDown ? -1.0 : 1.0;
        final begin = Offset(0, isIncoming ? direction * 0.8 : -direction * 0.8);
        return ClipRect(
          child: FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(begin: begin, end: Offset.zero).animate(animation),
              child: child,
            ),
          ),
        );
      },
      child: Text(
        localizeDigits('${widget.count}', Localizations.localeOf(context).languageCode),
        key: ValueKey(widget.count),
        style: widget.style,
      ),
    );
  }
}
