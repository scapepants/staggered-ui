import 'package:flutter/animation.dart';

/// Timing configuration that maps list item indexes onto animation intervals.
///
/// An item with index `i` starts after `staggerDelay * i` and runs for
/// [itemDuration]. Index 0 starts immediately at time zero.
class StaggerCurve {
  const StaggerCurve({
    this.itemDuration = const Duration(milliseconds: 350),
    this.staggerDelay = const Duration(milliseconds: 60),
    this.curve = Curves.easeOutCubic,
  })  : assert(itemDuration > Duration.zero),
        assert(staggerDelay >= Duration.zero);

  /// How long a single item takes to animate in.
  final Duration itemDuration;

  /// Delay between the start of consecutive items.
  final Duration staggerDelay;

  /// Easing applied to each item's fade and slide.
  final Curve curve;

  /// Total time needed to animate [itemCount] items.
  Duration totalDuration(int itemCount) {
    if (itemCount <= 0) return itemDuration;
    final micros =
        itemDuration.inMicroseconds + staggerDelay.inMicroseconds * (itemCount - 1);
    return Duration(microseconds: micros);
  }

  /// Normalized interval for the item at [index] within [itemCount] items.
  ///
  /// The returned [Interval] already carries [curve], so calling
  /// `interval.transform(controller.value)` yields the eased item progress.
  Interval intervalFor(int index, int itemCount) {
    final totalMicros = totalDuration(itemCount).inMicroseconds;
    final startMicros = staggerDelay.inMicroseconds * index;
    final endMicros = startMicros + itemDuration.inMicroseconds;
    return Interval(
      (startMicros / totalMicros).clamp(0.0, 1.0),
      (endMicros / totalMicros).clamp(0.0, 1.0),
      curve: curve,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is StaggerCurve &&
            other.itemDuration == itemDuration &&
            other.staggerDelay == staggerDelay &&
            other.curve == curve;
  }

  @override
  int get hashCode => Object.hash(itemDuration, staggerDelay, curve);
}
