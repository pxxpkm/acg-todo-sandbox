import 'package:flutter/material.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/presentation/widgets/poster_image_widget.dart';

/// Cover-forward “book brick”: poster face + right thickness + page edge.
///
/// Static 2.5D (not a game mesh). Used by face-mode bookshelf rows.
class BookBlock extends StatelessWidget {
  final Item item;
  final double width;
  final double height;
  final double thickness;
  final BoxFit imageFit;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Extra yaw in radians (row-level perspective).
  final double yaw;

  const BookBlock({
    super.key,
    required this.item,
    required this.width,
    required this.height,
    required this.thickness,
    this.imageFit = BoxFit.cover,
    this.onTap,
    this.onLongPress,
    this.yaw = -0.14, // ~−8°
  });

  @override
  Widget build(BuildContext context) {
    final typeColor = AppColors.getTypeColor(item.type);
    final pageEdge = Color.lerp(AppColors.paperElevated, typeColor, 0.12)!;
    final sideDeep = Color.lerp(typeColor, Colors.black, 0.35)!;

    return SizedBox(
      width: width + thickness,
      height: height,
      child: Transform(
        alignment: Alignment.centerLeft,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0014)
          ..rotateY(yaw),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Drop shadow under the block
            Positioned(
              left: 4,
              right: 2,
              bottom: -6,
              height: 14,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(2, 6),
                    ),
                  ],
                ),
              ),
            ),
            // Right thickness slab
            Positioned(
              right: 0,
              top: 3,
              bottom: 3,
              width: thickness,
              child: Transform(
                alignment: Alignment.centerLeft,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(-1.15),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(2),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        sideDeep.withValues(alpha: 0.95),
                        pageEdge,
                        sideDeep.withValues(alpha: 0.75),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                    border: Border(
                      left: BorderSide(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),
            ),
            // Cover face
            Positioned(
              left: 0,
              top: 0,
              width: width,
              height: height,
              child: Material(
                color: Colors.transparent,
                elevation: 0,
                child: InkWell(
                  onTap: onTap,
                  onLongPress: onLongPress,
                  borderRadius: BorderRadius.circular(5),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.28),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: typeColor.withValues(alpha: 0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          PosterImageWidget(
                            posterUrl: item.posterUrl,
                            type: item.type,
                            fit: imageFit,
                          ),
                          // Soft left spine shade
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              width: 10,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withValues(alpha: 0.35),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Bottom title strip
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.78),
                                  ],
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(5, 16, 5, 5),
                                child: Text(
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                  ),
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
            ),
          ],
        ),
      ),
    );
  }
}

/// Deterministic slight yaw variation per id (radians).
double bookBlockYawFor(String itemId, {double base = -0.14}) {
  final h = itemId.hashCode;
  final jitter = ((h % 7) - 3) * 0.012; // ±0.036
  return base + jitter;
}
