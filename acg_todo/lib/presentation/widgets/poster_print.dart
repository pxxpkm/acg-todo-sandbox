import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/poster_ink.dart';

void _star(Canvas canvas, Offset center, double r, Color color) {
  final star = Path();
  for (var i = 0; i < 8; i++) {
    final p = center + Offset.fromDirection(i * pi / 4, i.isEven ? r : r * .23);
    if (i == 0) {
      star.moveTo(p.dx, p.dy);
    } else {
      star.lineTo(p.dx, p.dy);
    }
  }
  canvas.drawPath(star..close(), Paint()..color = color);
}

/// Three miniature landscapes drawn in a common 200 × 320 print space.
class PosterPrint extends CustomPainter {
  final int index;
  const PosterPrint(this.index);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200, size.height / 320);
    final inks = PosterInk.prints[index];
    const foil = PosterInk.gold;
    const light = PosterInk.paper;
    final rng = Random(51 + index);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .65
      ..color = foil;
    const area = Rect.fromLTWH(0, 0, 200, 320);
    canvas.clipRRect(RRect.fromRectAndRadius(area, const Radius.circular(9)));
    canvas.drawRect(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [...inks, inks.first],
          stops: const [0, .47, .7, 1],
        ).createShader(area),
    );
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(11, 11, 178, 298));
    for (int i = 0; i < 150; i++) {
      final p = Offset(rng.nextDouble() * 200, rng.nextDouble() * 207);
      canvas.drawCircle(
        p,
        rng.nextDouble() * .8,
        Paint()..color = light.withValues(alpha: rng.nextDouble()),
      );
    }
    const c = Offset(100, 128);
    void ring(double r, double a) =>
        canvas.drawCircle(c, r, line..color = foil.withValues(alpha: a));
    ring(107, .35);
    ring(74, .65);
    ring(70, .35);
    ring(43, .8);
    for (int i = 0; i < 72; i++) {
      final v = Offset.fromDirection(i * pi / 36);
      canvas.drawLine(
        c + v * 47,
        c + v * (i % 3 == 0 ? 65 : 52),
        line..color = foil.withValues(alpha: i % 3 == 0 ? .8 : .42),
      );
    }
    if (index == 0) {
      canvas.drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addOval(Rect.fromCircle(center: c, radius: 33)),
          Path()..addOval(
            Rect.fromCircle(center: c + const Offset(13, -9), radius: 29),
          ),
        ),
        Paint()..color = light,
      );
      _star(canvas, c + const Offset(13, -9), 13, foil);
    } else if (index == 1) {
      canvas.save();
      canvas.translate(100, 128);
      canvas.rotate(-.45);
      final orbit = Rect.fromCenter(
        center: Offset.zero,
        width: 113,
        height: 21,
      );
      canvas.drawOval(orbit, line..color = light);
      canvas.drawCircle(
        Offset.zero,
        28,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [light, foil, Colors.deepOrangeAccent],
          ).createShader(const Rect.fromLTWH(-28, -28, 56, 56)),
      );
      for (int i = -4; i <= 4; i++) {
        final y = i * 5.0;
        final x = sqrt(28 * 28 - y * y);
        canvas.drawLine(
          Offset(-x, y),
          Offset(x, y),
          line..color = inks[1].withValues(alpha: .45),
        );
      }
      canvas.drawArc(
        orbit,
        0,
        pi,
        false,
        line
          ..color = light
          ..strokeWidth = 2,
      );
      line.strokeWidth = .65;
      canvas.restore();
    } else {
      canvas.drawCircle(c, 30, Paint()..color = foil);
      ring(33, 1);
      for (int i = 0; i < 12; i++) {
        final p = c + Offset.fromDirection(i * pi / 6, 38);
        _star(canvas, p, 4, light);
      }
    }
    for (int i = 0; i < 8; i++) {
      _star(
        canvas,
        c + Offset.fromDirection(i * pi / 4, 74),
        i.isEven ? 8 : 4,
        light,
      );
    }
    // Layered ridgelines and fine engraved contours.
    for (int j = 0; j < 5; j++) {
      final path = Path()..moveTo(0, 330);
      double drift = 0;
      for (int i = 0; i <= 200; i += 2) {
        drift = drift * .86 + (rng.nextDouble() - .5) * 4;
        path.lineTo(
          i.toDouble(),
          210 +
              17 * j +
              drift +
              12 * sin(i / 32 + index + j * 1.4) +
              5 * sin(i / 14 + j),
        );
      }
      path.lineTo(200, 330);
      canvas.drawPath(
        path,
        Paint()..color = Color.lerp(inks[1], inks.first, j / 4)!,
      );
      for (int k = 0; k < 5; k++) {
        canvas.drawPath(
          path.shift(Offset(0, k * 3.0)),
          line..color = foil.withValues(alpha: k == 0 ? .85 : .15),
        );
      }
    }
    canvas.restore();
    for (final inset in [5.0, 10.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(area.deflate(inset), const Radius.circular(5)),
        line
          ..color = foil
          ..strokeWidth = inset == 5 ? 1 : .55,
      );
    }
    for (final x in [10.0, 190.0]) {
      for (final y in [10.0, 310.0]) {
        final p = Offset(x, y);
        canvas.drawCircle(p, 6, Paint()..color = inks.first);
        _star(canvas, p, 6, foil);
      }
    }
    for (final y in [29.0, 290.0]) {
      final p = Offset(100, y);
      _star(canvas, p, 11, light);
      for (final side in [-1, 1]) {
        canvas.drawLine(
          p + Offset(side * 15.0, 0),
          p + Offset(side * 49.0, 0),
          line,
        );
        _star(canvas, p + Offset(side * 54.0, 0), 3, foil);
      }
    }
  }

  @override
  bool shouldRepaint(PosterPrint old) => old.index != index;
}

class PosterSky extends CustomPainter {
  final double burst;
  final Color tint;
  const PosterSky(this.burst, this.tint);
  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(33);
    final c = size.center(Offset.zero);
    for (int i = 0; i < 210; i++) {
      final p = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      final color = PosterInk.paper.withValues(alpha: rng.nextDouble() * .6);
      if (i % 11 == 0) {
        _star(canvas, p, 2 + rng.nextDouble() * 5, color);
      } else {
        canvas.drawCircle(p, rng.nextDouble() * 1.25, Paint()..color = color);
      }
    }
    if (burst <= 0 || burst >= 1) return;
    for (int i = 0; i < 100; i++) {
      final v = Offset.fromDirection(rng.nextDouble() * pi * 2);
      final p =
          c +
          v *
              size.shortestSide *
              (.17 +
                  (.34 + rng.nextDouble() * .42) *
                      Curves.easeOut.transform(burst));
      _star(
        canvas,
        p,
        3 + rng.nextDouble() * 10,
        (i.isEven ? PosterInk.paper : tint).withValues(alpha: 1 - burst),
      );
    }
  }

  @override
  bool shouldRepaint(PosterSky old) => old.burst != burst || old.tint != tint;
}
