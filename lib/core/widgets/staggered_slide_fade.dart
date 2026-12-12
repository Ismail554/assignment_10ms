import 'dart:async';
import 'dart:math' as math;

import 'package:assignment/core/theme/app_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Smooth staggered fade + upward slide entrance for list items.
class StaggeredSlideFade extends StatefulWidget {
  const StaggeredSlideFade({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  State<StaggeredSlideFade> createState() => _StaggeredSlideFadeState();
}

class _StaggeredSlideFadeState extends State<StaggeredSlideFade> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: AppMotion.medium);
  late final Animation<double> _curved = CurvedAnimation(parent: _controller, curve: AppMotion.enter);
  late final Animation<Offset> _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(_curved);

  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (context.reduceMotion) {
      _controller.value = 1.0;
      return;
    }

    final delay = AppMotion.stagger * math.min(widget.index, AppMotion.maxStaggeredItems);
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curved,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
