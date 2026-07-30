import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Desktop/web pointer-parallax: tilts [child] in 3D towards the mouse.
///
/// Touch devices never fire hover events, so it is a no-op there.
/// Honours 「減少動效」(MediaQuery.disableAnimations) by not wrapping.
class TiltCard extends StatefulWidget {
  final Widget child;

  /// Max rotation in degrees on each axis.
  final double maxTiltDeg;

  /// When false, renders [child] untouched (no listeners, no transforms).
  final bool enabled;

  const TiltCard({
    super.key,
    required this.child,
    this.maxTiltDeg = 4,
    this.enabled = true,
  });

  @override
  State<TiltCard> createState() => TiltCardState();
}

@visibleForTesting
class TiltCardState extends State<TiltCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Tween<Offset> _tween = Tween(begin: Offset.zero, end: Offset.zero);
  Offset _current = Offset.zero;

  /// Normalized pointer offset, -1..1 on both axes (test-visible).
  Offset get currentOffset => _current;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void animateTo(Offset target) {
    if (target == _current) return;
    _tween = Tween(begin: _current, end: target);
    _controller
      ..stop()
      ..forward(from: 0);
  }

  void _onHover(PointerEvent event) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final local = box.globalToLocal(event.position);
    final dx = (local.dx / box.size.width) * 2 - 1;
    final dy = (local.dy / box.size.height) * 2 - 1;
    animateTo(Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0)));
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? true;
    if (!widget.enabled || reduce) return widget.child;

    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => animateTo(Offset.zero),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          _current = _tween.evaluate(
            CurvedAnimation(
              parent: _controller,
              curve: Curves.easeOutCubic,
            ),
          );
          final rad = widget.maxTiltDeg * math.pi / 180;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateX(-_current.dy * rad)
              ..rotateY(_current.dx * rad),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
