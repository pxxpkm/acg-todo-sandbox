import 'package:flutter/material.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/presentation/widgets/poster_image_widget.dart';

/// Cover Flow carousel: centre 2:3 poster + angled neighbours.
///
/// Each card is **letterboxed into a true 2:3 frame** (no weird aspect crop).
/// [clipBehavior] is none so slight 3D yaw is not sliced by the viewport.
class HeroCoverFlow extends StatefulWidget {
  final List<Item> pool;
  final int index;
  final ValueChanged<int> onIndexChanged;
  final void Function(Item item) onOpenCenter;
  final void Function(Item item)? onLongPressCenter;

  /// Fraction of viewport width for the centre card slot.
  final double viewportFraction;

  const HeroCoverFlow({
    super.key,
    required this.pool,
    required this.index,
    required this.onIndexChanged,
    required this.onOpenCenter,
    this.onLongPressCenter,
    this.viewportFraction = 0.70,
  });

  @override
  State<HeroCoverFlow> createState() => HeroCoverFlowState();
}

class HeroCoverFlowState extends State<HeroCoverFlow> {
  late PageController _page;
  bool _jumping = false;

  // Start away from the first page so both neighbours are visible.
  int get initial =>
      widget.pool.length > 1 ? widget.pool.length * 1000 + widget.index : 0;

  PageController controller() => PageController(
    keepPage: false,
    initialPage: initial,
    viewportFraction: widget.viewportFraction.clamp(.55, .88),
  );

  @override
  void initState() {
    super.initState();
    _page = controller();
  }

  @override
  void didUpdateWidget(covariant HeroCoverFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewportFraction != widget.viewportFraction ||
        oldWidget.pool.length != widget.pool.length) {
      _page.dispose();
      _page = controller();
      _jumping = false;
      return;
    }
    final n = widget.pool.length;
    if (n < 2 || oldWidget.index == widget.index || !_page.hasClients) return;
    final current = (_page.page ?? initial.toDouble()).round();
    final forward = (widget.index - current) % n;
    if (forward == 0) return;
    final target = current + (forward > n / 2 ? forward - n : forward);
    if (MediaQuery.disableAnimationsOf(context)) {
      _page.jumpToPage(target);
      return;
    }
    _jumping = true;
    _page
        .animateToPage(
          target,
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
          if (mounted) _jumping = false;
        });
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _onPageChanged(int i) {
    if (_jumping) return;
    final idx = i % widget.pool.length;
    if (idx != widget.index) widget.onIndexChanged(idx);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pool.isEmpty) return const SizedBox.shrink();

    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final n = widget.pool.length;

    return PageView.builder(
      controller: _page,
      itemCount: n == 1 ? 1 : null,
      clipBehavior: Clip.none,
      padEnds: true,
      onPageChanged: _onPageChanged,
      physics: n < 2
          ? const NeverScrollableScrollPhysics()
          : const BouncingScrollPhysics(),
      itemBuilder: (context, i) {
        final item = widget.pool[i % n];
        return AnimatedBuilder(
          animation: _page,
          builder: (context, child) {
            double delta = 0;
            if (_page.hasClients && _page.position.haveDimensions) {
              final page = _page.page ?? initial.toDouble();
              delta = page - i;
            } else {
              delta = (initial - i).toDouble();
            }
            return _CoverCard(
              item: item,
              delta: delta,
              reduceMotion: reduce,
              isCenter: delta.abs() < 0.35,
              onTap: () {
                if (delta.abs() < 0.45) {
                  widget.onOpenCenter(item);
                } else if (i % n != widget.index) {
                  widget.onIndexChanged(i % n);
                }
              },
              onLongPress: delta.abs() < 0.45
                  ? () => widget.onLongPressCenter?.call(item)
                  : null,
            );
          },
        );
      },
    );
  }
}

class _CoverCard extends StatelessWidget {
  final Item item;
  final double delta;
  final bool reduceMotion;
  final bool isCenter;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _CoverCard({
    required this.item,
    required this.delta,
    required this.reduceMotion,
    required this.isCenter,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final d = delta.clamp(-2.0, 2.0);
    final abs = d.abs();

    // Milder geometry so 16:9 / phone don't clip aggressively.
    final rotY = reduceMotion ? 0.0 : (-d * 0.48);
    final scale = reduceMotion ? 1.0 : (1.0 - abs * 0.05).clamp(0.88, 1.0);
    final opacity = (1.0 - abs * 0.22).clamp(0.42, 1.0);
    final lift = reduceMotion ? 0.0 : -abs * 4;
    final accent = AppColors.getTypeColor(item.type);

    // True 2:3 poster frame — avoids PageView slot stretching/cropping.
    Widget card = AspectRatio(
      aspectRatio: 2 / 3,
      child: Material(
        color: Colors.transparent,
        elevation: isCenter ? 12 : 3,
        shadowColor: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCenter
                    ? accent.withValues(alpha: 0.55)
                    : Colors.white.withValues(alpha: 0.14),
                width: isCenter ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isCenter ? 0.4 : 0.22),
                  blurRadius: isCenter ? 20 : 10,
                  offset: Offset(d.sign * 4, 10),
                ),
                if (isCenter)
                  BoxShadow(
                    color: accent.withValues(alpha: 0.18),
                    blurRadius: 24,
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.5),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PosterImageWidget(
                    posterUrl: item.posterUrl,
                    type: item.type,
                    // cover inside 2:3 is correct for ACG posters; slot is 2:3 now
                    fit: BoxFit.cover,
                  ),
                  if (!isCenter)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: d < 0
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          end: d < 0
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          colors: [
                            Colors.black.withValues(alpha: 0.12),
                            Colors.black.withValues(alpha: 0.4),
                          ],
                        ),
                      ),
                    ),
                  if (!reduceMotion && abs > 0.2)
                    Align(
                      alignment: d < 0
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Container(
                        width: 4,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: d < 0
                                ? [
                                    Colors.black.withValues(alpha: 0.45),
                                    Colors.white.withValues(alpha: 0.06),
                                  ]
                                : [
                                    Colors.white.withValues(alpha: 0.06),
                                    Colors.black.withValues(alpha: 0.45),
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

    Widget framed = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Center(child: card),
    );

    if (reduceMotion) {
      return Opacity(opacity: opacity, child: framed);
    }

    final m = Matrix4.identity()
      ..setEntry(3, 2, 0.0009)
      ..translateByDouble(d * 10, lift, 0, 1)
      ..rotateY(rotY)
      ..scaleByDouble(scale, scale, 1, 1);

    return Opacity(
      opacity: opacity,
      child: Transform(
        alignment: Alignment.center,
        transform: m,
        filterQuality: FilterQuality.medium,
        child: framed,
      ),
    );
  }
}
