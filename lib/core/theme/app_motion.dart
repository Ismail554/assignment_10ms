import 'package:material_ui/material_ui.dart';

/// Shared motion tokens so every animation in the app feels like one system.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);

  /// Delay between list items in a staggered entrance.
  static const Duration stagger = Duration(milliseconds: 45);

  /// Only the first few items are staggered; later ones just fade in.
  static const int maxStaggeredItems = 8;

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;
  static const Curve standard = Curves.easeInOutCubic;
}

extension MotionContext on BuildContext {
  /// True when the user asked the OS to reduce or remove animations.
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  /// Returns [duration], or zero when reduced motion is on.
  Duration motion(Duration duration) => reduceMotion ? Duration.zero : duration;
}
