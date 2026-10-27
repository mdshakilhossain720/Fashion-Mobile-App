import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';

/// [Badge] whose count pops in and that gives [child] a small bump each
/// time the count increases.
class AnimatedCountBadge extends StatefulWidget {
  const AnimatedCountBadge({
    super.key,
    required this.count,
    required this.child,
    this.offset = const Offset(7, -5),
  });

  final int count;
  final Widget child;
  final Offset offset;

  @override
  State<AnimatedCountBadge> createState() => _AnimatedCountBadgeState();
}

class _AnimatedCountBadgeState extends State<AnimatedCountBadge>
    with SingleTickerProviderStateMixin {
  late final _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(AnimatedCountBadge old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count) _bump.forward(from: 0);
  }

  @override
  void dispose() {
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.count;
    return AnimatedBuilder(
      animation: _bump,
      builder: (_, child) => Transform.scale(
        scale: 1 + 0.28 * math.sin(math.pi * _bump.value),
        child: child,
      ),
      child: Badge(
        isLabelVisible: count > 0,
        offset: widget.offset,
        label: AnimatedSwitcher(
          duration: AppDurations.fast,
          transitionBuilder: (child, a) =>
              ScaleTransition(scale: a, child: child),
          child: Text(count > 99 ? '99+' : '$count', key: ValueKey(count)),
        ),
        child: widget.child,
      ),
    );
  }
}
