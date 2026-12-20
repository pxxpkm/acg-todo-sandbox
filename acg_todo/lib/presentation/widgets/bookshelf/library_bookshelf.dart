import 'dart:async';
import 'dart:math' as math;
import 'shelf_flight.dart';
import 'cat_walk.dart';
import '../../../core/utils/item_display.dart';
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
class LibraryBookshelf extends StatefulWidget {
  final ValueChanged<Item>? onShelfDetails;
  final List<Item> items;

  /// auto (spines only) | large | comfortable | compact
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
    this.onShelfDetails,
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
  State<LibraryBookshelf> createState() => _ShelfState();
}

class _ShelfState extends State<LibraryBookshelf>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  final _stack = GlobalKey();
  final _bed = GlobalKey();
  final _keys = <int, GlobalKey<_ShelfBookState>>{};
  late final AnimationController _motion;
  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this);
  }

  bool _choosing = false;
  Offset _from = Offset.zero, _to = Offset.zero;
  Size _catSize = Size.zero;
  bool _jump = false;
  String? _last;

  @override
  void dispose() {
    _motion.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Offset _foot(BuildContext ctx) {
    final box = ctx.findRenderObject()! as RenderBox;
    return box.localToGlobal(
      box.size.bottomCenter(Offset.zero),
      ancestor: _stack.currentContext!.findRenderObject(),
    );
  }

  Future<void> _pick(int first, int columns, double extent) async {
    if (_choosing || widget.items.isEmpty || _bed.currentContext == null) {
      return;
    }
    final art = widget.items
        .where((i) => (i.posterUrl ?? '').isNotEmpty)
        .toList();
    final pool = art.isEmpty ? [...widget.items] : art;
    if (pool.length > 1) pool.removeWhere((i) => i.id == _last);
    final chosen = pool[math.Random().nextInt(pool.length)];
    final index = widget.items.indexOf(chosen);
    final row = index < first ? 0 : 1 + (index - first) ~/ columns;
    final quiet = MediaQuery.disableAnimationsOf(context);
    _from = _foot(_bed.currentContext!);
    _catSize = (_bed.currentContext!.findRenderObject()! as RenderBox).size;
    _to = _from;
    _jump = row > 0;
    _motion.value = 0;
    setState(() => _choosing = true);
    try {
      final position = _scroll.position;
      final goal = (extent * row).clamp(0.0, position.maxScrollExtent);
      final duration = Duration(milliseconds: _jump ? 800 : 660);
      if (quiet) {
        _scroll.jumpTo(goal);
      } else {
        await Future.wait([
          _scroll.animateTo(goal, duration: duration, curve: Curves.easeInOut),
          _motion.animateTo(.30, duration: duration).orCancel,
        ]);
      }
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !_scroll.hasClients) return;
      final target = _keys[index]?.currentState;
      if (target == null || target.widget.item.id != chosen.id) return;
      _to = _foot(target.context);
      if (!quiet) {
        final walk = Duration(
          milliseconds: (610 + (_from.dx - _to.dx).abs() * .85).round(),
        );
        await _motion.animateTo(.8, duration: walk).orCancel;
        if (!target.mounted) return;
        target._hover.forward();
        await _motion
            .animateTo(1, duration: const Duration(milliseconds: 490))
            .orCancel;
      }
      if (!mounted ||
          !target.mounted ||
          target.widget.item.id != chosen.id ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      _last = chosen.id;
      target._hover.reverse();
      unawaited(target._open());
    } on TickerCanceled {
      // The shelf was replaced during the walk.
    } finally {
      if (mounted) setState(() => _choosing = false);
    }
  }

  Widget _walk(Size size) {
    final t = _motion.value;
    final w = _catSize.width;
    final h = _catSize.height;
    final jump = const Interval(.16, .30, curve: Curves.easeInOut).transform(t);
    final run = const Interval(.30, .76, curve: Curves.easeInOut).transform(t);
    final landing = _from.dy.clamp(0.0, size.height);
    final footY =
        landing -
        h * (1 - CatWalk.floor) * (1 - jump) +
        (_to.dy - landing) * run -
        (_jump ? 34 : 16) * math.sin(math.pi * jump);
    final flip = t > .30 && _to.dx > size.width - w * .85;
    final end = _to.dx + (flip ? -w * .42 : w * .42);
    final x = _from.dx + (end - _from.dx) * run;
    final cycles = ((end - _from.dx).abs() / 150).round().clamp(1, 8);
    return Stack(
      children: [
        Positioned(
          left: x - w / 2,
          top: footY - h * CatWalk.floor,
          width: w,
          height: h,
          child: Opacity(
            opacity: 1 - const Interval(.94, 1).transform(t),
            child: Transform.flip(
              flipX: flip,
              child: CustomPaint(
                painter: CatWalk(time: t, cycles: cycles),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items, density = widget.density;
    final spine = widget._spine;
    final onOpenItem = widget.onOpenItem,
        onIncrement = widget.onIncrement,
        onMenu = widget.onMenu,
        onReorder = widget.onReorder;
    final imageFit = widget.imageFit,
        focusedItemId = widget.focusedItemId,
        titleSimpToTrad = widget.titleSimpToTrad;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final layout = SpineLayout(width, density, items.length);
        final perRow = spine
            ? layout.columns
            : shelfBooksPerRow(width, density);
        final first = spine ? layout.first : perRow;
        final rows = [
          if (items.isNotEmpty) items.take(first).toList(),
          ...shelfChunk(items.skip(first).toList(), perRow),
        ];
        final dark = AppColors.currentPack.isDark;
        final height = layout.height;
        final extent = height + 63; // 14 top, 21 plank, 18 inset, 10 bay gap
        final list = ListView.builder(
          controller: _scroll,
          itemExtent: spine ? extent : null,
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 96),
          itemCount: rows.length,
          itemBuilder: (_, r) {
            return _CabinetBay(
              dark: dark,
              child: _ShelfRow(
                items: rows[r],
                owner: this,
                layout: layout,
                first: first,
                perRow: perRow,
                extent: extent,
                density: density,
                contentWidth: width,
                spineMode: spine,
                firstIndex: r == 0 ? 0 : first + (r - 1) * perRow,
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
        if (!spine) return list;
        return Stack(
          key: _stack,
          fit: StackFit.expand,
          children: [
            AbsorbPointer(absorbing: _choosing, child: list),
            if (_choosing && !MediaQuery.disableAnimationsOf(context))
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _motion,
                  builder: (_, _) => _walk(constraints.biggest),
                ),
              ),
          ],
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

  final SpineLayout layout;
  final _ShelfState owner;
  final int first, perRow;
  final double extent;
  const _ShelfRow({
    required this.owner,
    required this.layout,
    required this.first,
    required this.perRow,
    required this.extent,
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
    final spineW = layout.width;
    final spineH = layout.height;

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
                      )!.withValues(alpha: 0.92),
                      Color.lerp(
                        AppColors.paperElevated,
                        const Color(0xFF1A120C),
                        AppColors.currentPack.isDark ? 0.45 : 0.18,
                      )!.withValues(alpha: 0.95),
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
              if (spineMode) SizedBox(height: spineH),
              for (var i = 0; i < items.length; i++) ...[
                // Tiny air gap so spines read as separate books
                if (i > 0) SizedBox(width: spineMode ? layout.gap : 12),
                _ShelfBook(
                  key: owner._keys.putIfAbsent(
                    firstIndex + i,
                    () => GlobalKey<_ShelfBookState>(),
                  ),
                  item: items[i],
                  spineMode: spineMode,
                  faceWidth: faceW,
                  faceHeight: faceH,
                  thickness: thick,
                  spineWidth: spineW,
                  spineHeight: spineH * (1 - (items[i].id.hashCode % 10) * .01),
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
              if (spineMode && firstIndex == 0)
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Tooltip(
                      message:
                          Localizations.localeOf(context).languageCode == 'zh'
                          ? '請貓店長揀一本'
                          : 'Let the cat choose',
                      child: InkWell(
                        key: const ValueKey('shelf-cat'),
                        onTap: () => owner._pick(first, perRow, extent),
                        child: SizedBox(
                          key: owner._bed,
                          width: math.min(contentWidth * .22, spineH * .96),
                          child: AspectRatio(
                            aspectRatio: CatWalk.aspect,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRect(
                                  clipper: const _BookStackClip(),
                                  child: Image.asset(
                                    'assets/shelf/cat.png',
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                if (!owner._choosing ||
                                    MediaQuery.disableAnimationsOf(context))
                                  const CustomPaint(painter: CatWalk()),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (!spineMode || firstIndex != 0) const Spacer(),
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
    super.key,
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
    _hidePeek();
    _hover.dispose();
    super.dispose();
  }

  ScrollPosition? _scroll;
  OverlayEntry? _peek;
  Timer? _delay;
  bool _away = false;

  void _hidePeek() {
    _scroll?.removeListener(_hidePeek);
    _scroll = null;
    _delay?.cancel();
    _peek?.remove();
    _peek?.dispose();
    _peek = null;
  }

  Rect get _slot {
    final box = context.findRenderObject()! as RenderBox;
    return (box.localToGlobal(Offset.zero) & box.size).shift(
      Offset(0, -_hover.value * shelfSpineHoverLift),
    );
  }

  void _setHover(bool on) {
    if (!on) _hidePeek();
    if (on == _pointerInside) return;
    _pointerInside = on;
    if (!MediaQuery.disableAnimationsOf(context)) {
      if (on) {
        _hover.forward();
      } else {
        _hover.reverse();
      }
    }
    if (!on ||
        _away ||
        _dragOver ||
        !widget.spineMode ||
        (widget.item.posterUrl ?? '').isEmpty) {
      return;
    }
    _scroll = Scrollable.maybeOf(context)?.position;
    _scroll?.addListener(_hidePeek);
    _delay = Timer(const Duration(milliseconds: 165), () {
      if (!mounted ||
          !_pointerInside ||
          _away ||
          _dragOver ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      final slot = _slot;
      final title = displayTitle(
        widget.item.title,
        simpToTrad: widget.titleSimpToTrad,
      );
      _peek = OverlayEntry(
        builder: (_) => ShelfPeek(slot: slot, title: title, item: widget.item),
      );
      Overlay.of(context, rootOverlay: true).insert(_peek!);
    });
  }

  @override
  void didUpdateWidget(_ShelfBook oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item) _hidePeek();
  }

  @override
  void deactivate() {
    _hidePeek();
    super.deactivate();
  }

  Future<void> _open() async {
    if (_away) return;
    _hidePeek();
    final shelf = context.findAncestorWidgetOfExactType<LibraryBookshelf>()!;
    final details = shelf.onShelfDetails;
    if (!widget.spineMode ||
        details == null ||
        (widget.item.posterUrl ?? '').isEmpty) {
      widget.onOpenItem(widget.item);
      return;
    }
    final slot = _slot;
    setState(() => _away = true);
    try {
      final selected = await takeFromShelf(
        context,
        List.unmodifiable(shelf.items),
        widget.flatIndex,
        slot,
        widget.titleSimpToTrad,
      );
      if (mounted && selected != null) details(selected);
    } finally {
      if (mounted) setState(() => _away = false);
    }
  }

  void _menu() => widget.onMenu?.call(widget.item);

  @override
  Widget build(BuildContext context) {
    final rest = widget.spineMode
        ? const ShelfLean(rotationDeg: 0, dy: 0)
        : shelfLeanFor(widget.item.id);
    final canReorder = widget.onReorder != null;
    final lift = widget.spineMode ? shelfSpineHoverLift : shelfHoverLift;

    late final Widget core;
    if (widget.spineMode) {
      core = BookSpine(
        item: widget.item,
        hitPad: 0,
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
              child: _MiniIconButton(icon: Icons.more_vert, onTap: _menu),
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
            onDragStarted: _hidePeek,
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
        onEnter: (e) {
          if (e.kind.name == "mouse") _setHover(true);
        },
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
          child: Opacity(opacity: _away ? 0 : 1, child: book),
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
      color: (accent ? AppColors.accent : AppColors.paperElevated).withValues(
        alpha: 0.92,
      ),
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
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(3),
              ),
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

/// Keep the stack below the sleeping cat visible while the cat is away.
class _BookStackClip extends CustomClipper<Rect> {
  const _BookStackClip();
  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, size.height * CatWalk.floor, size.width, size.height);
  @override
  bool shouldReclip(_BookStackClip oldClipper) => false;
}
