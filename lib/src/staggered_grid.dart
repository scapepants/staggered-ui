import 'package:flutter/widgets.dart';

import 'stagger_curve.dart';

/// A lazy grid whose cells fade and slide in with a staggered start.
///
/// Cells animate in row-major order using [stagger], which is useful for
/// compact card grids where a single vertical list would waste space.
class StaggeredGrid extends StatefulWidget {
  const StaggeredGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.crossAxisCount = 2,
    this.stagger = const StaggerCurve(),
    this.padding = EdgeInsets.zero,
    this.mainAxisSpacing = 12,
    this.crossAxisSpacing = 12,
    this.childAspectRatio = 1,
    this.offset = const Offset(0, 16),
  })  : assert(itemCount >= 0),
        assert(crossAxisCount > 0);

  /// Number of cells to build.
  final int itemCount;

  /// Builds the cell at the given index.
  final IndexedWidgetBuilder itemBuilder;

  /// Number of columns in the grid.
  final int crossAxisCount;

  /// Stagger timing configuration shared by all cells.
  final StaggerCurve stagger;

  /// Padding applied around the grid.
  final EdgeInsetsGeometry padding;

  /// Vertical spacing between rows.
  final double mainAxisSpacing;

  /// Horizontal spacing between columns.
  final double crossAxisSpacing;

  /// Width-to-height ratio of each cell.
  final double childAspectRatio;

  /// Starting translation in logical pixels before a cell eases into place.
  final Offset offset;

  @override
  State<StaggeredGrid> createState() => _StaggeredGridState();
}

class _StaggeredGridState extends State<StaggeredGrid>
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
  void didUpdateWidget(covariant StaggeredGrid oldWidget) {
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
    return GridView.builder(
      padding: widget.padding,
      itemCount: widget.itemCount,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        mainAxisSpacing: widget.mainAxisSpacing,
        crossAxisSpacing: widget.crossAxisSpacing,
        childAspectRatio: widget.childAspectRatio,
      ),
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
