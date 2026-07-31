import 'package:flutter/material.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_shadows.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/presentation/widgets/bookshelf/book_block.dart';
import 'package:acg_todo/presentation/widgets/bookshelf/book_spine.dart';
import 'package:acg_todo/presentation/widgets/bookshelf/shelf_math.dart';
import 'package:acg_todo/presentation/widgets/motion/fade_slide_in.dart';

/// Wooden bookshelf: **spine** (upright true books) or **face** (cover bricks).
///
/// Long-press / ⋮ → [onMenu]. Long-press-drag → [onReorder].
class LibraryBookshelf extends StatelessWidget {
  final List<Item> items;

  /// `home_grid_density`: large | comfortable | compact
  final String density;

  /// `spine` | `face` — default spine (true bookshelf).
  final String shelfStyle;
  final void Function(Item item) onOpenItem;
  final void Function(Item item)? onIncrement;
  final void Function(Item item)? onMenu;
  final void Function(int oldIndex, int newIndex)? onReorder;
  final BoxFit imageFit;
  final String? focusedItemId;
  final bool titleSimpToTrad;

  const LibraryBookshelf({
    super.key,
    required this.items,
    required this.density,
    this.shelfStyle = 'spine',
    required this.onOpenItem,
    this.onIncrement,
    this.onMenu,
    this.onReorder,
    this.imageFit = BoxFit.cover,
    this.focusedItemId,
    this.titleSimpToTrad = false,
  });

  bool get _spine => isShelfSpineStyle(shelfStyle);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final perRow = _spine
            ? shelfSpinesPerRow(width, density)
            : shelfBooksPerRow(width, density);
        final rows = shelfChunk(items, perRow);
        final dark = AppColors.currentPack.isDark;

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 96),
          itemCount: rows.length,
          itemBuilder: (_, r) {
            return _CabinetBay(
              dark: dark,
              child: _ShelfRow(
                items: rows[r],
                density: density,
                contentWidth: width,
                spineMode: _spine,
                firstIndex: r * perRow,
                onOpenItem: onOpenItem,
                onIncrement: onIncrement,
                onMenu: onMenu,
                onReorder: onReorder,
                imageFit: imageFit,
                focusedItemId: focusedItemId,
                titleSimpToTrad: titleSimpToTrad,
              ),
            );
          },
        );
      },
    );
  }
}

/// One shelf bay: optional side rails + row + thick plank.
class _CabinetBay extends StatelessWidget {
  final bool dark;
  final Widget child;

  const _CabinetBay({required this.dark, required this.child});

  @override
  Widget build(BuildContext context) {
    final side = dark ? const Color(0xFF3A2818) : const Color(0xFF8B5E3C);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SideRail(color: side, dark: dark),
            Expanded(child: child),
            _SideRail(color: side, dark: dark),
          ],
        ),
      ),
    );
  }
}

class _SideRail extends StatelessWidget {
  final Color color;
  final bool dark;

  const _SideRail({required this.color, required this.dark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color.lerp(color, Colors.black, dark ? 0.25 : 0.15)!,
            color,
            Color.lerp(color, Colors.white, dark ? 0.08 : 0.2)!,
          ],
        ),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _ShelfRow extends StatelessWidget {
  final List<Item> items;
  final String density;
  final double contentWidth;
  final bool spineMode;
  final int firstIndex;
  final void Function(Item item) onOpenItem;
  final void Function(Item item)? onIncrement;
  final void Function(Item item)? onMenu;
  final void Function(int oldIndex, int newIndex)? onReorder;
  final BoxFit imageFit;
  final String? focusedItemId;
  final bool titleSimpToTrad;

  const _ShelfRow({
    required this.items,
    required this.density,
    required this.contentWidth,
    required this.spineMode,
    required this.firstIndex,
    required this.onOpenItem,
    this.onIncrement,
    this.onMenu,
    this.onReorder,
    required this.imageFit,
    this.focusedItemId,
    required this.titleSimpToTrad,
  });

  @override
  Widget build(BuildContext context) {
    final faceW = shelfBookWidth(density, contentWidth: contentWidth);
    final faceH = faceW * 1.5;
    final thick = shelfFaceThickness(density);
    final spineW = shelfSpineWidth(density, contentWidth: contentWidth);
    final spineH = shelfSpineHeight(density, contentWidth: contentWidth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cabinet interior: recessed dark bay for spines; softer for face.
        Container(
          padding: EdgeInsets.fromLTRB(
            spineMode ? 10 : 12,
            spineMode ? 14 : 8,
            spineMode ? 10 : 12,
            0,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: spineMode
                  ? [
                      Color.lerp(
                            AppColors.paperBg,
                            const Color(0xFF2A1E14),
                            AppColors.currentPack.isDark ? 0.55 : 0.22,
                          )!
                          .withValues(alpha: 0.92),
                      Color.lerp(
                            AppColors.paperElevated,
                            const Color(0xFF1A120C),
                            AppColors.currentPack.isDark ? 0.45 : 0.18,
                          )!
                          .withValues(alpha: 0.95),
                    ]
                  : [
                      AppColors.paperBg.withValues(alpha: 0.15),
                      AppColors.paperElevated.withValues(alpha: 0.35),
                    ],
            ),
            boxShadow: spineMode
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                      spreadRadius: -2,
                    ),
                  ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                // Tiny air gap so spines read as separate books
                if (i > 0) SizedBox(width: spineMode ? 3.5 : 12),
                _ShelfBook(
                  item: items[i],
                  spineMode: spineMode,
                  faceWidth: faceW,
                  faceHeight: faceH,
                  thickness: thick,
                  spineWidth: spineW,
                  spineHeight: spineH,
                  flatIndex: firstIndex + i,
                  entranceIndex: firstIndex + i,
                  onOpenItem: onOpenItem,
                  onIncrement: onIncrement,
                  onMenu: onMenu,
                  onReorder: onReorder,
                  imageFit: imageFit,
                  focused: focusedItemId == items[i].id,
                  titleSimpToTrad: titleSimpToTrad,
                ),
              ],
              const Spacer(),
            ],
          ),
        ),
        const _WoodPlank(),
        const SizedBox(height: 18),
      ],
    );
  }
}

class _ShelfBook extends StatefulWidget {
  final Item item;
  final bool spineMode;
  final double faceWidth;
  final double faceHeight;
  final double thickness;
  final double spineWidth;
  final double spineHeight;
  final int flatIndex;
  final int entranceIndex;
  final void Function(Item item) onOpenItem;
  final void Function(Item item)? onIncrement;
  final void Function(Item item)? onMenu;
  final void Function(int oldIndex, int newIndex)? onReorder;
  final BoxFit imageFit;
  final bool focused;
  final bool titleSimpToTrad;

  const _ShelfBook({
    required this.item,
    required this.spineMode,
    required this.faceWidth,
    required this.faceHeight,
    required this.thickness,
    required this.spineWidth,
    required this.spineHeight,
    required this.flatIndex,
    required this.entranceIndex,
    required this.onOpenItem,
    this.onIncrement,
    this.onMenu,
    this.onReorder,
    required this.imageFit,
    this.focused = false,
    required this.titleSimpToTrad,
  });

  @override
  State<_ShelfBook> createState() => _ShelfBookState();
}

class _ShelfBookState extends State<_ShelfBook>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hover;
  bool _pointerInside = false;
  bool _dragOver = false;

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

  void _open() => widget.onOpenItem(widget.item);

  void _menu() => widget.onMenu?.call(widget.item);

  @override
  Widget build(BuildContext context) {
    final rest = widget.spineMode
        ? shelfSpineLeanFor(widget.item.id)
        : shelfLeanFor(widget.item.id);
    final canReorder = widget.onReorder != null;
    final lift = widget.spineMode ? shelfSpineHoverLift : shelfHoverLift;

    late final Widget core;
    if (widget.spineMode) {
      core = BookSpine(
        item: widget.item,
        width: widget.spineWidth,
        height: widget.spineHeight,
        simpToTrad: widget.titleSimpToTrad,
        highlighted: widget.focused || _dragOver,
        onTap: _open,
        onLongPress: canReorder ? null : (widget.onMenu != null ? _menu : null),
      );
    } else {
      core = BookBlock(
        item: widget.item,
        width: widget.faceWidth,
        height: widget.faceHeight,
        thickness: widget.thickness,
        imageFit: widget.imageFit,
        yaw: bookBlockYawFor(widget.item.id),
        onTap: _open,
        onLongPress: canReorder ? null : (widget.onMenu != null ? _menu : null),
      );
    }

    // +1 / menu affordance chip for face mode (spine is too narrow)
    Widget body = core;
    if (!widget.spineMode &&
        (widget.onIncrement != null || widget.onMenu != null)) {
      body = Stack(
        clipBehavior: Clip.none,
        children: [
          core,
          if (widget.onMenu != null)
            Positioned(
              top: 4,
              left: 4,
              child: _MiniIconButton(
                icon: Icons.more_vert,
                onTap: _menu,
              ),
            ),
          if (widget.onIncrement != null)
            Positioned(
              bottom: 28,
              right: widget.thickness + 4,
              child: _MiniIconButton(
                icon: Icons.add,
                onTap: () => widget.onIncrement!(widget.item),
                accent: true,
              ),
            ),
        ],
      );
    }

    Widget book = body;
    if (canReorder) {
      book = DragTarget<int>(
        onWillAcceptWithDetails: (d) => d.data != widget.flatIndex,
        onMove: (_) {
          if (!_dragOver) setState(() => _dragOver = true);
        },
        onLeave: (_) {
          if (_dragOver) setState(() => _dragOver = false);
        },
        onAcceptWithDetails: (d) {
          setState(() => _dragOver = false);
          widget.onReorder!(d.data, widget.flatIndex);
        },
        builder: (context, candidate, rejected) {
          final hot = candidate.isNotEmpty || _dragOver;
          return LongPressDraggable<int>(
            data: widget.flatIndex,
            delay: const Duration(milliseconds: 280),
            feedback: Material(
              elevation: 10,
              color: Colors.transparent,
              child: Opacity(opacity: 0.9, child: core),
            ),
            childWhenDragging: Opacity(opacity: 0.25, child: core),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                boxShadow: hot
                    ? [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.5),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              child: body,
            ),
          );
        },
      );
    }

    return FadeSlideIn(
      index: widget.entranceIndex,
      child: MouseRegion(
        onEnter: (_) => _setHover(true),
        onExit: (_) => _setHover(false),
        child: AnimatedBuilder(
          animation: _hover,
          builder: (context, child) {
            final lean = shelfLeanAtHover(rest, _hover.value, lift: lift);
            final pull = widget.focused && _hover.value < 0.01
                ? lift * 0.4
                : 0.0;
            return Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..translateByDouble(0.0, lean.dy - pull, 0.0, 1.0)
                ..rotateZ(lean.rotationRad),
              child: child,
            );
          },
          child: book,
        ),
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool accent;

  const _MiniIconButton({
    required this.icon,
    required this.onTap,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: (accent ? AppColors.accent : AppColors.paperElevated)
          .withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 26,
          height: 26,
          child: Icon(
            icon,
            size: 15,
            color: accent ? Colors.white : AppColors.inkPrimary,
          ),
        ),
      ),
    );
  }
}

/// Thick wooden shelf plank with top highlight + underside shadow.
class _WoodPlank extends StatelessWidget {
  const _WoodPlank();

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.currentPack.isDark;
    final top = dark ? const Color(0xFF7A5636) : const Color(0xFFD4A574);
    final mid = dark ? const Color(0xFF5C3F26) : const Color(0xFFB07D4F);
    final bottom = dark ? const Color(0xFF3A2818) : const Color(0xFF7A5230);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        children: [
          // Top face (lighter)
          Container(
            height: 5,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: dark ? 0.2 : 0.45),
                  top,
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [mid, bottom],
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(3),
              ),
              boxShadow: [
                ...AppShadows.soft,
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: dark ? 0.12 : 0.35),
                ),
              ),
            ),
            child: const SizedBox(height: 16),
          ),
        ],
      ),
    );
  }
}
