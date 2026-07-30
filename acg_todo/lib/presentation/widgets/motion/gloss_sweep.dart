import 'package:flutter/material.dart';

/// 海報光線掃過：a faint diagonal light band crosses the stage once every
/// ~13s (first 1.4s of the loop). Self-contained; honours 減少動效.
class GlossSweep extends StatefulWidget {
  const GlossSweep({super.key});

  @override
  State<GlossSweep> createState() => _GlossSweepState();
}

class _GlossSweepState extends State<GlossSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 13))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        // Sweep occupies the first 12% of each loop (~1.5s of 13s).
        final t = (_c.value / 0.12).clamp(0.0, 1.0);
        final visible = _c.value <= 0.12 && t > 0.02 && t < 0.98;
        return IgnorePointer(
          child: Opacity(
            opacity: visible ? 0.16 : 0,
            child: FractionalTranslation(
              translation: Offset(t * 2.4 - 1.2, 0),
              child: Transform.rotate(
                angle: 0.32,
                child: Center(
                  child: Container(
                    width: 90,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: 0.7),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
