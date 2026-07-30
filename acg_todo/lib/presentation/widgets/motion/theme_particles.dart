import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:acg_todo/core/theme/app_colors.dart';

/// Very light ambient particles for Home Hero (theme-flavoured).
///
/// - sakura → petals
/// - night / ink → dust stars
/// - others → sparse paper flecks
///
/// Honours [MediaQuery.disableAnimations] and [enabled].
class ThemeParticles extends StatefulWidget {
  final bool enabled;
  final String packId;

  const ThemeParticles({
    super.key,
    required this.enabled,
    required this.packId,
  });

  @override
  State<ThemeParticles> createState() => _ThemeParticlesState();
}

class _ThemeParticlesState extends State<ThemeParticles>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late List<_Particle> _particles;
  Duration _elapsed = Duration.zero;
  final _rng = math.Random(42);

  @override
  void initState() {
    super.initState();
    _particles = _spawn(widget.packId);
    _ticker = createTicker((elapsed) {
      _elapsed = elapsed;
      if (mounted) setState(() {});
    });
    if (widget.enabled) _ticker.start();
  }

  @override
  void didUpdateWidget(covariant ThemeParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.packId != widget.packId) {
      _particles = _spawn(widget.packId);
    }
    if (widget.enabled && !_ticker.isActive) {
      _ticker.start();
    } else if (!widget.enabled && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  List<_Particle> _spawn(String packId) {
    final kind = _kindFor(packId);
    final count = kind == _ParticleKind.petal ? 8 : 6;
    return List.generate(count, (i) {
      return _Particle(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        size: 3 + _rng.nextDouble() * 5,
        speed: 0.012 + _rng.nextDouble() * 0.02,
        sway: 0.3 + _rng.nextDouble() * 0.7,
        phase: _rng.nextDouble() * math.pi * 2,
        kind: kind,
        rot: _rng.nextDouble() * math.pi,
      );
    });
  }

  _ParticleKind _kindFor(String packId) {
    switch (packId) {
      case 'sakura':
        return _ParticleKind.petal;
      case 'night':
      case 'ink':
        return _ParticleKind.star;
      default:
        return _ParticleKind.fleck;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!widget.enabled || reduce) return const SizedBox.shrink();

    return IgnorePointer(
      child: CustomPaint(
        painter: _ParticlePainter(
          particles: _particles,
          t: _elapsed.inMilliseconds / 1000.0,
          packId: widget.packId,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

enum _ParticleKind { petal, star, fleck }

class _Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double sway;
  final double phase;
  final double rot;
  final _ParticleKind kind;

  const _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.sway,
    required this.phase,
    required this.rot,
    required this.kind,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;
  final String packId;

  _ParticlePainter({
    required this.particles,
    required this.t,
    required this.packId,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    for (final p in particles) {
      final y = (p.y + t * p.speed) % 1.2 - 0.1;
      final x =
          (p.x + math.sin(t * p.sway + p.phase) * 0.04) % 1.05;
      final ox = x * size.width;
      final oy = y * size.height;
      final paint = Paint()..style = PaintingStyle.fill;

      switch (p.kind) {
        case _ParticleKind.petal:
          paint.color = const Color(0xFFFFB7C5).withValues(alpha: 0.55);
          canvas.save();
          canvas.translate(ox, oy);
          canvas.rotate(p.rot + t * 0.4);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 1.4,
              height: p.size * 0.7,
            ),
            paint,
          );
          canvas.restore();
        case _ParticleKind.star:
          paint.color = Colors.white.withValues(alpha: 0.35 + 0.2 * math.sin(t * 2 + p.phase));
          canvas.drawCircle(Offset(ox, oy), p.size * 0.35, paint);
        case _ParticleKind.fleck:
          final base = AppColors.accent.withValues(alpha: 0.22);
          paint.color = base;
          canvas.drawCircle(Offset(ox, oy), p.size * 0.28, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.packId != packId;
}
