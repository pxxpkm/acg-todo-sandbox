import 'package:flutter/material.dart';

/// Per-index entrance delay for grid/list stagger-in.
Duration staggerDelay(
  int index, {
  Duration step = const Duration(milliseconds: 35),
  Duration maxDelay = const Duration(milliseconds: 420),
}) {
  final ms = index * step.inMilliseconds;
  return Duration(
    milliseconds: ms > maxDelay.inMilliseconds ? maxDelay.inMilliseconds : ms,
  );
}

/// One-shot fade + rise entrance: plays once when the widget is first
/// inserted (never replays on rebuilds). Respects 減少動效.
class FadeSlideIn extends StatefulWidget {
  final int index;
  final Widget child;
  final Duration delay;
  final Duration duration;

  FadeSlideIn({
    super.key,
    required this.index,
    required this.child,
    Duration? delay,
    this.duration = const Duration(milliseconds: 280),
  }) : delay = delay ?? staggerDelay(index);

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    _opacity = Tween<double>(begin: 0, end: 1).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curved);
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) return widget.child;
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
