import 'package:flutter/widgets.dart';

import 'stagger_curve.dart';

/// A lazy list whose children fade and slide in with a staggered start.
///
/// Each child at index `i` animates during its [StaggerCurve.intervalFor]
/// window, offsetting from [offset] back to its layout position while fading
/// from transparent to opaque.
class StaggeredList extends StatefulWidget {
  const StaggeredList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.stagger = const StaggerCurve(),
    this.padding = EdgeInsets.zero,
    this.offset = const Offset(0, 16),
    this.shrinkWrap = false,
    this.physics,
  }) : assert(itemCount >= 0);

  /// Number of items to build.
  final int itemCount;

  /// Builds the child at the given index.
  final IndexedWidgetBuilder itemBuilder;

  /// Stagger timing configuration.
  final StaggerCurve stagger;

  /// Padding applied around the list.
  final EdgeInsetsGeometry padding;

  /// Starting translation in logical pixels before an item eases into place.
  final Offset offset;

  /// Whether the list should size itself to its contents.
  final bool shrinkWrap;

  /// Scroll physics forwarded to the underlying [ListView].
  final ScrollPhysics? physics;

  @override
  State<StaggeredList> createState() => _StaggeredListState();
}

class _StaggeredListState extends State<StaggeredList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.stagger.totalDuration(widget.itemCount),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant StaggeredList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount == widget.itemCount &&
        oldWidget.stagger == widget.stagger) {
      return;
    }
    _controller.duration = widget.stagger.totalDuration(widget.itemCount);
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: widget.padding,
      shrinkWrap: widget.shrinkWrap,
      physics: widget.physics,
      itemCount: widget.itemCount,
      itemBuilder: (context, index) {
        final interval = widget.stagger.intervalFor(index, widget.itemCount);
        final child = widget.itemBuilder(context, index);
        return AnimatedBuilder(
          animation: _controller,
          child: child,
          builder: (context, child) {
            final progress = interval.transform(_controller.value);
            if (progress <= 0) {
              return Opacity(opacity: 0, child: child);
            }
            return Opacity(
              opacity: progress,
              child: Transform.translate(
                offset: widget.offset * (1 - progress),
                child: child,
              ),
            );
          },
        );
      },
    );
  }
}
