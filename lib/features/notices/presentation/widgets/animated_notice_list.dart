import 'package:assignment/core/theme/app_motion.dart';
import 'package:assignment/features/notices/domain/notice.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';

/// Animated list wrapper that smoothly animates insertions (Undo / rollback)
/// and removals (marking read while viewing Unread) while keeping in-place updates fluid.
class AnimatedNoticeList extends StatefulWidget {
  const AnimatedNoticeList({
    required this.notices,
    required this.itemBuilder,
    required this.removedItemBuilder,
    super.key,
  });

  final List<Notice> notices;
  final Widget Function(BuildContext context, Notice notice, int index) itemBuilder;
  final Widget Function(BuildContext context, Notice notice) removedItemBuilder;

  @override
  State<AnimatedNoticeList> createState() => _AnimatedNoticeListState();
}

class _AnimatedNoticeListState extends State<AnimatedNoticeList> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  late final List<Notice> _items = List<Notice>.of(widget.notices);

  @override
  void didUpdateWidget(AnimatedNoticeList oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newIds = widget.notices.map((notice) => notice.id).toSet();
    final removeDuration = context.motion(AppMotion.medium);
    final insertDuration = context.motion(AppMotion.medium);

    // 1. Remove items no longer in the incoming filtered list (reverse index order).
    for (var i = _items.length - 1; i >= 0; i--) {
      if (!newIds.contains(_items[i].id)) {
        final removed = _items.removeAt(i);
        _listKey.currentState?.removeItem(
          i,
          (context, animation) => _buildRemovedItem(context, removed, animation),
          duration: removeDuration,
        );
      }
    }

    // 2. Insert new items and update/reorder existing items in place.
    for (var i = 0; i < widget.notices.length; i++) {
      final incoming = widget.notices[i];
      final existingIndex = _items.indexWhere((notice) => notice.id == incoming.id);
      if (existingIndex == -1) {
        _items.insert(i, incoming);
        _listKey.currentState?.insertItem(i, duration: insertDuration);
      } else {
        _items[existingIndex] = incoming;
        if (existingIndex != i) {
          final moved = _items.removeAt(existingIndex);
          _items.insert(i, moved);
        }
      }
    }
  }

  Widget _buildRemovedItem(BuildContext context, Notice notice, Animation<double> animation) {
    if (context.reduceMotion) return const SizedBox.shrink();

    final exitCurve = CurveTween(curve: AppMotion.exit);
    final curved = animation.drive(exitCurve);

    return IgnorePointer(
      child: FadeTransition(
        opacity: curved,
        child: SizeTransition(
          sizeFactor: curved,
          alignment: Alignment.topCenter,
          child: SlideTransition(
            position: animation.drive(Tween(begin: const Offset(0.04, 0), end: Offset.zero).chain(exitCurve)),
            child: Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: widget.removedItemBuilder(context, notice),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInsertedItem(BuildContext context, int index, Animation<double> animation) {
    final notice = _items[index];
    final content = Padding(
      padding: EdgeInsets.only(bottom: index == _items.length - 1 ? 0 : 10.h),
      child: widget.itemBuilder(context, notice, index),
    );

    if (context.reduceMotion) return content;

    final curved = animation.drive(CurveTween(curve: AppMotion.enter));
    return FadeTransition(
      opacity: curved,
      child: SizeTransition(sizeFactor: curved, alignment: Alignment.topCenter, child: content),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedList(
      key: _listKey,
      initialItemCount: _items.length,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
      itemBuilder: _buildInsertedItem,
    );
  }
}
