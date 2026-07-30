import 'package:flutter/material.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_shadows.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/presentation/widgets/bookshelf/shelf_math.dart';
import 'package:acg_todo/presentation/widgets/motion/book_flip.dart';
import 'package:acg_todo/presentation/widgets/motion/fade_slide_in.dart';
import 'package:acg_todo/presentation/widgets/poster_card.dart';

/// 原木書架 view: rows of slightly-leaning posters standing on wood planks.
///
/// Display-only (no drag sort); callers fall back to the wall grid for
/// manual-sort / multi-select sessions.
class LibraryBookshelf extends StatelessWidget {
  final List<Item> items;

  /// `home_grid_density`: large | comfortable | compact
  final String density;
  final void Function(Item item) onOpenItem;
  final void Function(Item item)? onIncrement;
  final BoxFit imageFit;

  /// Keyboard / gamepad focus highlight (library hotkeys).
  final String? focusedItemId;

  const LibraryBookshelf({
    super.key,
    required this.items,
    required this.density,
    required this.onOpenItem,
    this.onIncrement,
    this.imageFit = BoxFit.cover,
    this.focusedItemId,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final perRow = shelfBooksPerRow(width, density);
        final rows = shelfChunk(items, perRow);
        final bookW = shelfBookWidth(density);
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
          itemCount: rows.length,
          itemBuilder: (_, r) => _ShelfRow(
            items: rows[r],
            bookWidth: bookW,
            firstIndex: r * perRow,
            onOpenItem: onOpenItem,
            onIncrement: onIncrement,
            imageFit: imageFit,
            focusedItemId: focusedItemId,
          ),
        );
      },
    );
  }
}

class _ShelfRow extends StatelessWidget {
  final List<Item> items;
  final double bookWidth;
  final int firstIndex;
  final void Function(Item item) onOpenItem;
  final void Function(Item item)? onIncrement;
  final BoxFit imageFit;
  final String? focusedItemId;

  const _ShelfRow({
    required this.items,
    required this.bookWidth,
    required this.firstIndex,
    required this.onOpenItem,
    this.onIncrement,
    required this.imageFit,
    this.focusedItemId,
  });

  @override
  Widget build(BuildContext context) {
    final bookH = bookWidth * 1.5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                _LeaningBook(
                  item: items[i],
                  width: bookWidth,
                  height: bookH,
                  entranceIndex: firstIndex + i,
                  onOpenItem: onOpenItem,
                  onIncrement: onIncrement,
                  imageFit: imageFit,
                  focused: focusedItemId == items[i].id,
                ),
              ],
            ],
          ),
        ),
        const _WoodPlank(),
        const SizedBox(height: 26),
      ],
    );
  }
}

class _LeaningBook extends StatefulWidget {
  final Item item;
  final double width;
  final double height;
  final int entranceIndex;
  final void Function(Item item) onOpenItem;
  final void Function(Item item)? onIncrement;
  final BoxFit imageFit;
  final bool focused;

  const _LeaningBook({
    required this.item,
    required this.width,
    required this.height,
    required this.entranceIndex,
    required this.onOpenItem,
    this.onIncrement,
    required this.imageFit,
    this.focused = false,
  });

  @override
  State<_LeaningBook> createState() => _LeaningBookState();
}

class _LeaningBookState extends State<_LeaningBook>
    with SingleTickerProviderStateMixin {
  final _flipKey = GlobalKey<BookFlipState>();
  late final AnimationController _hover;
  bool _pointerInside = false;

  @override
  void initState() {
    super.initState();
    _hover = AnimationController(vsync: this, duration: shelfHoverDuration);
  }

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  void _setHover(bool on) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) return;
    if (on == _pointerInside) return;
    _pointerInside = on;
    if (on) {
      _hover.forward();
    } else {
      _hover.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rest = shelfLeanFor(widget.item.id);
    return FadeSlideIn(
      index: widget.entranceIndex,
      child: MouseRegion(
        onEnter: (_) => _setHover(true),
        onExit: (_) => _setHover(false),
        child: AnimatedBuilder(
          animation: _hover,
          builder: (context, child) {
            final lean = shelfLeanAtHover(rest, _hover.value);
            final liftBoost = widget.focused && _hover.value < 0.01
                ? shelfHoverLift * 0.45
                : 0.0;
            return Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..translateByDouble(0.0, lean.dy - liftBoost, 0.0, 1.0)
                ..rotateZ(lean.rotationRad),
              child: child,
            );
          },
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  if (_pointerInside || widget.focused) ...[
                    BoxShadow(
                      color: AppColors.accent.withValues(
                        alpha: widget.focused ? 0.55 : 0.4,
                      ),
                      blurRadius: widget.focused ? 22 : 20,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ],
                border: (_pointerInside || widget.focused)
                    ? Border.all(
                        color: AppColors.accent,
                        width: widget.focused ? 2.5 : 2,
                      )
                    : null,
              ),
              child: BookFlip(
                key: _flipKey,
                child: PosterCard(
                  item: widget.item,
                  density: PosterCardDensity.poster,
                  imageFit: widget.imageFit,
                  // 撳一下：微微翻開本書先飛入詳情（返回時自動翻埋）。
                  onTap: () => _flipKey.currentState?.open(() {
                    widget.onOpenItem(widget.item);
                    return Future.value(null);
                  }),
                  onIncrement: widget.onIncrement == null
                      ? null
                      : () => widget.onIncrement!(widget.item),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wooden shelf plank: two-tone gradient + top highlight + underside shadow.
/// Tone follows the bound theme pack (lighter wood on light themes).
class _WoodPlank extends StatelessWidget {
  const _WoodPlank();

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.currentPack.isDark;
    final top = dark ? const Color(0xFF6E4E34) : const Color(0xFFC08E61);
    final bottom = dark ? const Color(0xFF42301F) : const Color(0xFF7C5734);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, bottom],
          ),
          borderRadius: BorderRadius.circular(2.5),
          boxShadow: AppShadows.soft,
          border: Border(
            top: BorderSide(
              color: Colors.white.withValues(alpha: dark ? 0.16 : 0.38),
            ),
          ),
        ),
        child: const SizedBox(height: 13),
      ),
    );
  }
}
