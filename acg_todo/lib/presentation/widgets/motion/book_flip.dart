import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 「本書開合」flipping container: tapping the book peeks it open (rotateY
/// around the left spine + slight lift) just before navigating, then flips
/// back when the pushed route pops. Honours 減少動效 (skips straight to nav).
class BookFlip extends StatefulWidget {
  final Widget child;

  const BookFlip({super.key, required this.child});

  @override
  State<BookFlip> createState() => BookFlipState();
}

/// Public because the bookshelf drives it via [GlobalKey].
class BookFlipState extends State<BookFlip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _angle;
  late final Animation<double> _scale;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    final curved = CurvedAnimation(parent: _c, curve: Curves.easeIn);
    _angle = Tween<double>(begin: 0, end: -20 * math.pi / 180).animate(curved);
    _scale = Tween<double>(begin: 1.0, end: 1.05).animate(curved);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  bool get isBusy => _busy;

  /// Peek open, run [navigate], then flip back after the route pops.
  Future<void> open(Future<Object?> Function() navigate) async {
    if (_busy) return;
    _busy = true;
    try {
      final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (reduce) {
        await navigate();
        return;
      }
      await _c.forward();
      if (!mounted) return;
      await navigate();
      if (mounted) {
        _busy = false; // let taps work while flip-back plays
        await _c.reverse();
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        return Transform(
          alignment: Alignment.centerLeft, // 書脊喺左邊
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(_angle.value)
            ..scaleByDouble(_scale.value, _scale.value, 1.0, 1.0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
