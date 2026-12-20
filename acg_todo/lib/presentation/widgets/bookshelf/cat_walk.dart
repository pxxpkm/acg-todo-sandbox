import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/cat_ink.dart';

/// A single tabby in the original 240 x 204 illustration coordinates.
/// The soles touch y=124. Idle and the first walking frame are identical.
class CatWalk extends CustomPainter {
  const CatWalk({this.time = 0, this.cycles = 1});
  final double time;
  final int cycles;

  static const aspect = 240 / 204;
  static const floor = 124 / 204;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    final scale = size.width / 240;
    c.scale(scale);
    c.translate(0, (size.height / scale - 204) * floor);
    double phase(double a, double b) =>
        Interval(a, b, curve: Curves.easeInOut).transform(time);
    final eyes = phase(0, .07);
    final rise = phase(.035, .19);
    final stride = phase(.30, .76);
    final step = math.sin(stride * cycles * 2 * math.pi);
    final reach = phase(.76, .86) - phase(.93, 1);
    final bob = step.abs() * 3;
    final lift = rise * 29 - bob;
    const fur = CatInk.ginger,
        cream = CatInk.cream,
        ink = CatInk.outline,
        stripe = CatInk.stripe;
    void line(Path p, Color color, double w) => c.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = w,
    );
    void body(Path p, {bool shaded = true}) {
      final paint = Paint()..color = fur;
      if (shaded) {
        paint.shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
          colors: [fur, CatInk.copper],
        ).createShader(p.getBounds());
      }
      c.drawPath(p, paint);
      line(p, ink, 2);
    }

    void oval(double x, double y, double w, double h, Color color) =>
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          Paint()..color = color,
        );
    oval(118, 124, 196, 9, Colors.black38);
    void leg(double x, double swing, bool far, {double tap = 0}) {
      final toe = x + 15 * swing - 49 * tap - 12 * (1 - rise);
      final y = 115 - 11 * math.max(0.0, swing) - 48 * tap;
      final p = Path()
        ..moveTo(x, 98 - lift)
        ..quadraticBezierTo(x + 5, 112 - 24 * tap, toe, y)
        ..relativeLineTo(-8, 0);
      line(p, ink, 21);
      line(p, far ? stripe : fur, 17);
      oval(toe - 6, y, 20, 15, far ? CatInk.shadow : cream);
    }

    leg(105, -step, true);
    leg(186, step, true);
    c.save();
    c.translate(0, -lift);
    body(
      Path()
        ..moveTo(43, 103)
        ..cubicTo(53, 39, 167, 7, 205, 58)
        ..cubicTo(238, 111, 196, 124, 164, 122)
        ..lineTo(65, 122)
        ..quadraticBezierTo(38, 120, 43, 103)
        ..close(),
    );
    oval(118, 103, 131, 37, cream);
    for (final x in [122.0, 140.0, 158.0, 183.0, 199.0]) {
      final y = x < 160
          ? 41.0
          : x == 183
          ? 47.0
          : 58.0;
      line(
        Path()
          ..moveTo(x, y)
          ..relativeQuadraticBezierTo(
            -5,
            10,
            x > 170 ? -7 : 2,
            x == 140 ? 23 : 17,
          ),
        stripe,
        7,
      );
    }
    c.restore();
    leg(158, -step, false);
    // Uncurl the tail from the paws, with stripes measured along its arc.
    final tail = Path()
      ..moveTo(193, 81 - lift)
      ..cubicTo(
        233,
        99 - lift,
        207 + 12 * rise,
        127 - 82 * rise,
        131 + 97 * rise,
        114 - 93 * rise + step * 7,
      );
    line(tail, ink, 25);
    line(tail, fur, 21);
    final arc = tail.computeMetrics().first;
    for (final fraction in [.25, .46, .65, .83]) {
      final point = arc.getTangentForOffset(arc.length * fraction)!;
      final normal = Offset.fromDirection(point.angle + math.pi / 2, 7.5);
      final a = point.position - normal, b = point.position + normal;
      line(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy),
        stripe,
        6,
      );
    }
    leg(67, step, false, tap: reach);
    // All features share this rigid head transform, including the whiskers.
    c.save();
    c.translate(64 - 7 * rise, 85 - lift - 9 * eyes + 5 * reach);
    c.rotate(-.065 * rise + .14 * reach);
    c.translate(-64, -85);
    body(
      Path()
        ..moveTo(28, 82)
        ..quadraticBezierTo(17, 61, 24, 40)
        ..lineTo(53, 58)
        ..quadraticBezierTo(68, 54, 82, 62)
        ..lineTo(111, 49)
        ..quadraticBezierTo(114, 65, 101, 85)
        ..cubicTo(109, 112, 92, 124, 60, 123)
        ..quadraticBezierTo(15, 119, 28, 82)
        ..close(),
    );
    c.drawPath(
      Path()
        ..moveTo(29, 70)
        ..quadraticBezierTo(24, 57, 27, 49)
        ..lineTo(45, 62)
        ..close()
        ..moveTo(90, 67)
        ..relativeLineTo(16, -10)
        ..relativeLineTo(-8, 20)
        ..close(),
      Paint()..color = CatInk.rose,
    );
    c.drawPath(
      Path()
        ..moveTo(27, 96)
        ..quadraticBezierTo(47, 101, 60, 86)
        ..quadraticBezierTo(64, 85, 66, 92)
        ..quadraticBezierTo(76, 107, 100, 99)
        ..quadraticBezierTo(97, 123, 60, 122)
        ..quadraticBezierTo(26, 118, 27, 96),
      Paint()..color = cream,
    );
    line(
      Path()
        ..moveTo(54, 62)
        ..relativeLineTo(3, 10)
        ..moveTo(66, 61)
        ..relativeLineTo(-2, 14)
        ..moveTo(76, 65)
        ..relativeLineTo(-4, 9)
        ..moveTo(29, 84)
        ..relativeLineTo(9, 4)
        ..moveTo(99, 92)
        ..relativeLineTo(-9, 2),
      stripe,
      4.8,
    );
    for (final p in [const Offset(46, 90), const Offset(78, 93)]) {
      final x = p.dx, y = p.dy;
      line(
        Path()
          ..moveTo(x - 6 + 3 * eyes, y)
          ..quadraticBezierTo(x, y + 7 * (1 - eyes), x + 6 - 3 * eyes, y + 1),
        ink,
        2,
      );
      if (eyes > 0) {
        oval(x, y, 7, 11 * eyes, ink);
        oval(x - 1, y - 2 * eyes, 2, 2 * eyes, cream);
      }
    }
    body(
      Path()
        ..moveTo(58, 99)
        ..lineTo(64, 100)
        ..lineTo(60, 103)
        ..close(),
      shaded: false,
    );
    line(
      Path()
        ..moveTo(60, 103)
        ..relativeQuadraticBezierTo(-2, 6, -7, 2)
        ..moveTo(60, 103)
        ..relativeQuadraticBezierTo(3, 6, 7, 3),
      ink,
      2,
    );
    line(
      Path()
        ..moveTo(42, 99)
        ..relativeLineTo(-29, -4)
        ..moveTo(42, 103)
        ..relativeLineTo(-29, 3)
        ..moveTo(81, 101)
        ..relativeLineTo(29, -1)
        ..moveTo(81, 105)
        ..relativeLineTo(26, 7),
      ink,
      1.3,
    );
    c.restore();
    if (reach > .65) {
      for (final a in [-2.4, -1.7, -3.0]) {
        final v = Offset.fromDirection(a);
        final p = const Offset(10, 60) + v * 7;
        line(
          Path()
            ..moveTo(p.dx, p.dy)
            ..relativeLineTo(v.dx * 9, v.dy * 9),
          CatInk.spark,
          3,
        );
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(CatWalk old) => old.time != time || old.cycles != cycles;
}
