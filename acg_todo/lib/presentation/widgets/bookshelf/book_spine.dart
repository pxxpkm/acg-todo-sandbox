import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/utils/item_display.dart';
import 'package:acg_todo/domain/entities/item.dart';

/// Upright spine-forward book — cloth/leather look, foil title, page edge.
class BookSpine extends StatelessWidget {
  final Item item;
  final double width;
  final double height;
  final bool simpToTrad;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool highlighted;

  /// Transparent horizontal padding for easier hit-testing.
  final double hitPad;

  const BookSpine({
    super.key,
    required this.item,
    required this.width,
    required this.height,
    this.simpToTrad = false,
    this.onTap,
    this.onLongPress,
    this.highlighted = false,
    this.hitPad = 5,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _spinePalette(item);
    final title = displayTitle(item.title, simpToTrad: simpToTrad);
    final maxChars = width >= 34 ? 12 : (width >= 26 ? 10 : 8);
    final label =
        title.length > maxChars ? '${title.substring(0, maxChars)}…' : title;
    final fontSize = width >= 36
        ? 12.5
        : (width >= 28 ? 11.0 : (width >= 22 ? 10.0 : 9.0));

    return SizedBox(
      width: width + hitPad * 2,
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: hitPad),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: BorderRadius.circular(2.5),
            child: Ink(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Soft contact shadow on the plank
                  Positioned(
                    left: 1,
                    right: 1,
                    bottom: -3,
                    height: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 6,
                            spreadRadius: -1,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Book body
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2.5),
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: palette.cloth,
                          stops: const [0.0, 0.12, 0.45, 0.78, 1.0],
                        ),
                        border: Border.all(
                          color: highlighted
                              ? AppColors.accent
                              : palette.edge,
                          width: highlighted ? 1.8 : 0.7,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.22),
                            blurRadius: 3,
                            offset: const Offset(1.2, 1.5),
                          ),
                          if (highlighted)
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Cloth grain (subtle diagonal hatch via gradient noise)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.04),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.06),
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ),
                              ),
                            ),
                            // Headband (top)
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: math.max(4.0, width * 0.18),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      palette.headband,
                                      palette.headband.withValues(alpha: 0.35),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.55, 1.0],
                                  ),
                                ),
                              ),
                            ),
                            // Page edge (right) — cream paper stack
                            Positioned(
                              top: 6,
                              bottom: 6,
                              right: 0,
                              width: math.max(2.5, width * 0.12),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      const Color(0xFFF5E6C8).withValues(
                                        alpha: 0.15,
                                      ),
                                      const Color(0xFFF7ECD4),
                                      const Color(0xFFE8D5B0),
                                      const Color(0xFFD4C09A),
                                    ],
                                    stops: const [0.0, 0.25, 0.7, 1.0],
                                  ),
                                ),
                                child: CustomPaint(
                                  painter: _PageLinesPainter(
                                    color: const Color(0xFFC4A878)
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                              ),
                            ),
                            // Spine hinge shadow (left)
                            Positioned(
                              top: 4,
                              bottom: 4,
                              left: 0,
                              width: math.max(3.0, width * 0.14),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.28),
                                      Colors.black.withValues(alpha: 0.08),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Gold double rule above title
                            Positioned(
                              top: height * 0.16,
                              left: 3,
                              right: math.max(3.0, width * 0.14),
                              child: Column(
                                children: [
                                  Container(
                                    height: 0.8,
                                    color: palette.foil.withValues(alpha: 0.75),
                                  ),
                                  const SizedBox(height: 1.5),
                                  Container(
                                    height: 0.6,
                                    color: palette.foil.withValues(alpha: 0.4),
                                  ),
                                ],
                              ),
                            ),
                            // Vertical foil title
                            Center(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: width * 0.08,
                                  top: height * 0.08,
                                  bottom: height * 0.1,
                                ),
                                child: RotatedBox(
                                  quarterTurns: 1,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: height * 0.72,
                                    ),
                                    child: Text(
                                      label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: palette.foil,
                                        fontSize: fontSize,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.1,
                                        height: 1.05,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.55,
                                            ),
                                            blurRadius: 2,
                                            offset: const Offset(0, 1),
                                          ),
                                          Shadow(
                                            color: palette.foil.withValues(
                                              alpha: 0.25,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Gold rule below title
                            Positioned(
                              bottom: height * 0.14,
                              left: 3,
                              right: math.max(3.0, width * 0.14),
                              child: Container(
                                height: 0.8,
                                color: palette.foil.withValues(alpha: 0.55),
                              ),
                            ),
                            // Foot band
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: math.max(5.0, width * 0.2),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.22),
                                      Colors.black.withValues(alpha: 0.38),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Tiny category pip at foot
                            Positioned(
                              bottom: 3,
                              left: 0,
                              right: math.max(2.0, width * 0.12),
                              child: Center(
                                child: Container(
                                  width: math.min(width * 0.45, 10),
                                  height: 2.2,
                                  decoration: BoxDecoration(
                                    color: palette.pip,
                                    borderRadius: BorderRadius.circular(1),
                                    boxShadow: [
                                      BoxShadow(
                                        color: palette.pip.withValues(
                                          alpha: 0.5,
                                        ),
                                        blurRadius: 3,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpinePalette {
  final List<Color> cloth;
  final Color foil;
  final Color headband;
  final Color edge;
  final Color pip;

  const _SpinePalette({
    required this.cloth,
    required this.foil,
    required this.headband,
    required this.edge,
    required this.pip,
  });
}

/// Cloth tones: category hue desaturated + warm library dyes, varied by id.
_SpinePalette _spinePalette(Item item) {
  final cat = AppColors.getTypeColor(item.type);
  final h = item.id.hashCode;
  // Cloth dye family 0..5
  final family = h.abs() % 6;
  final base = Color.lerp(
    _clothFamily(family),
    cat,
    0.28,
  )!;
  final deep = Color.lerp(base, const Color(0xFF1A120C), 0.55)!;
  final mid = Color.lerp(base, const Color(0xFF2C2118), 0.15)!;
  final lift = Color.lerp(base, Colors.white, 0.12)!;
  final foilWarm = Color.lerp(
    const Color(0xFFE8C872),
    cat,
    0.12,
  )!;
  final foil = Color.lerp(foilWarm, Colors.white, 0.15)!;

  return _SpinePalette(
    cloth: [
      deep,
      mid,
      lift,
      mid,
      Color.lerp(deep, Colors.black, 0.15)!,
    ],
    foil: foil,
    headband: Color.lerp(lift, foil, 0.25)!,
    edge: Colors.black.withValues(alpha: 0.4),
    pip: cat.withValues(alpha: 0.9),
  );
}

Color _clothFamily(int i) {
  // Warm library cloth / board dyes (not neon category)
  const dyes = [
    Color(0xFF5C3D2E), // cocoa
    Color(0xFF3E4A5C), // slate blue
    Color(0xFF4A3F55), // muted plum
    Color(0xFF3D5245), // forest
    Color(0xFF6B3A3A), // wine
    Color(0xFF4A4538), // olive brown
  ];
  return dyes[i % dyes.length];
}

/// Horizontal micro-lines suggesting paper edges on the page face.
class _PageLinesPainter extends CustomPainter {
  final Color color;

  _PageLinesPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.6;
    const step = 2.4;
    for (var y = 2.0; y < size.height - 2; y += step) {
      canvas.drawLine(Offset(0.5, y), Offset(size.width - 0.5, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PageLinesPainter oldDelegate) =>
      oldDelegate.color != color;
}
