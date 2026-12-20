import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:acg_todo/core/l10n/locale_settings.dart';
import 'package:acg_todo/core/theme/poster_ink.dart';
import 'package:acg_todo/core/utils/item_display.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/domain/services/gacha_rarity.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/daily_goal_provider.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';
import 'package:acg_todo/presentation/widgets/poster_image_widget.dart';
import 'cover_gallery.dart';
import 'poster_print.dart';

/// Pure-fun poster gacha popup. Does not change pin tiers or progress.
Future<void> showPosterGachaDialog(
  BuildContext context, {
  required List<Item> items,
  required void Function(Item item) onOpenItem,
}) {
  final l10n = AppLocalizations.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: l10n.gachaCloseBarrier,
    barrierColor: Colors.black.withValues(alpha: 0.68),
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220),
    pageBuilder: (ctx, a1, a2) {
      return PosterGachaDialog(items: items, onOpenItem: onOpenItem);
    },
    transitionBuilder: (ctx, anim, _, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween(
            begin: 0.92,
            end: 1.0,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
          child: child,
        ),
      );
    },
  );
}

class PosterGachaDialog extends ConsumerStatefulWidget {
  final List<Item> items;
  final void Function(Item item) onOpenItem;

  const PosterGachaDialog({
    super.key,
    required this.items,
    required this.onOpenItem,
  });

  @override
  ConsumerState<PosterGachaDialog> createState() => _PosterGachaDialogState();
}

class _PosterGachaDialogState extends ConsumerState<PosterGachaDialog>
    with SingleTickerProviderStateMixin {
  final _rng = Random();
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  );
  late final _art = widget.items
      .where((i) => i.posterUrl?.trim().isNotEmpty ?? false)
      .toList();
  late final _pool = _art.isEmpty ? widget.items : _art;
  final _deck = <Item>[];
  int? _picked;
  Item? _item;
  GachaRarity _rarity = GachaRarity.n;
  bool get _quiet => MediaQuery.disableAnimationsOf(context);

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _draw(int index) {
    if (_picked != null || _pool.isEmpty) return;
    if (_deck.isEmpty) {
      _deck.addAll(_pool);
      _deck.shuffle(_rng);
    }
    setState(() {
      _picked = index;
      _item = _deck.removeAt(index % _deck.length);
      _rarity = rollGachaRarity(_rng);
    });
    if (_quiet) {
      _turn.value = 1;
    } else {
      _turn.forward();
    }
  }

  void _again() {
    _turn.reset();
    setState(() {
      _picked = null;
      _item = null;
    });
  }

  void _open(Item item) {
    Navigator.pop(context);
    widget.onOpenItem(item);
  }

  Future<void> _setAsHomeHero(Item item) async {
    await ref.read(goalSettingsStoreProvider).pinHomeHero(item.id);
    if (!mounted) return;
    ref.read(dailyGoalTickProvider.notifier).state++;
    final l10n = AppLocalizations.of(context);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.setAsHomeHero(item.title)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  Widget _actions(
    AppLocalizations l,
    Item item,
    String title,
    bool compact,
    Color tint,
  ) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (!compact)
        Text(
          _rarity == GachaRarity.ssr
              ? l.gachaSsrTitle
              : '${_rarity.label}   ·   ${gachaFlavorL10n(l, _rarity.name)}',
          style: TextStyle(
            color: tint,
            fontSize: 13,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
          ),
        ),
      if (!compact) const SizedBox(height: 5),
      Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: PosterInk.paper,
          fontSize: compact ? 15 : 19,
          fontWeight: FontWeight.bold,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      if (!compact) const SizedBox(height: 12),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: PosterInk.gold,
                foregroundColor: PosterInk.sky,
              ),
              onPressed: _again,
              icon: const Icon(Icons.autorenew),
              label: Text(l.gachaAgain),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: PosterInk.paper),
              onPressed: () => _open(item),
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(l.gachaOpenItem),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: PosterInk.paper),
              onPressed: () => _setAsHomeHero(item),
              icon: const Icon(Icons.push_pin_outlined),
              label: Text(l.gachaSetHomeHero),
            ),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    final item = _item;
    final title = item == null
        ? ''
        : displayTitle(
            item.title,
            simpToTrad: ref.watch(goalSettingsStoreProvider).titleSimpToTrad,
          );
    final tint = _rarity == GachaRarity.n
        ? PosterInk.gold
        : Color.lerp(Color(gachaRarityArgb(_rarity)), PosterInk.paper, .36)!;
    return Material(
      color: PosterInk.sky,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth, h = box.maxHeight;
            final compact = h < 500;
            final width = min(235.0, min(w * .268, h * (compact ? .25 : .305)));
            final bottom = compact
                ? 88.0
                : 145.0 +
                      (MediaQuery.textScalerOf(context).scale(19) - 19).clamp(
                            0,
                            40,
                          ) *
                          3;
            final coverW = min(w - 32, max(48.0, (h - bottom - 24) * 2 / 3));
            final center = Offset(w / 2, h * .5);
            final result = Rect.fromCenter(
              center: Offset(w / 2, (h - bottom) / 2 + 6),
              width: coverW,
              height: coverW * 1.5,
            );
            final gap = width * 1.18;
            final stage = DecoratedBox(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  colors: [PosterInk.dusk, PosterInk.sky],
                  radius: .74,
                ),
              ),
              child: const SizedBox.expand(),
            );
            return AnimatedBuilder(
              animation: _turn,
              // Keep the same image stream during the flip, including data URLs.
              child: item == null
                  ? null
                  : PosterImageWidget(
                      posterUrl: item.posterUrl,
                      type: item.type,
                      fit: BoxFit.contain,
                    ),
              builder: (context, poster) {
                final t = _turn.value;
                final rise = const Interval(
                  0,
                  .68,
                  curve: Curves.easeInOutCubic,
                ).transform(t);
                final flip = const Interval(
                  .16,
                  .68,
                  curve: Curves.easeInOut,
                ).transform(t);
                final fade = 1 - const Interval(0, .26).transform(t);
                final show = const Interval(
                  .56,
                  .87,
                  curve: Curves.easeOut,
                ).transform(t);
                final burst = const Interval(.42, 1).transform(t);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(child: stage),
                    Positioned.fill(
                      child: CustomPaint(painter: PosterSky(burst, tint)),
                    ),
                    if (_pool.isEmpty)
                      Text(
                        l.folderEmptyTitle,
                        style: const TextStyle(color: PosterInk.paper),
                      )
                    else ...[
                      if (fade > 0)
                        Positioned(
                          bottom: h * .5 + width * .84 + min(55.0, h * .064),
                          child: Opacity(
                            opacity: fade,
                            child: Column(
                              children: [
                                if (!compact)
                                  const Text(
                                    'P O S T E R    ·    O R A C L E',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: PosterInk.gold,
                                      letterSpacing: 1.6,
                                    ),
                                  ),
                                if (!compact) const SizedBox(height: 13),
                                Text(
                                  zh ? '今夜，翻開哪一張？' : 'Pick a card',
                                  style: TextStyle(
                                    fontSize: compact
                                        ? 19
                                        : min(w * .065, 33.0),
                                    color: PosterInk.paper,
                                    letterSpacing: zh ? 2 : 1,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (fade > 0)
                        Positioned(
                          top: h * .5 + width * .92 + min(48.0, h * .054),
                          child: Opacity(
                            opacity: fade,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: PosterInk.gold,
                                minimumSize: const Size(148, 44),
                                side: const BorderSide(color: Colors.white24),
                              ),
                              onPressed: _picked == null
                                  ? () => _draw(_rng.nextInt(3))
                                  : null,
                              icon: const Icon(Icons.casino_outlined, size: 18),
                              label: Text(zh ? '交給命運' : 'Surprise me'),
                            ),
                          ),
                        ),
                      for (final i in [0, 2, 1])
                        if (i != _picked && fade > 0)
                          Positioned.fromRect(
                            rect: Rect.fromCenter(
                              center:
                                  center +
                                  Offset(
                                    (i - 1) * gap,
                                    width * (i == 1 ? -.06 : .06),
                                  ),
                              width: width,
                              height: width * 1.6,
                            ),
                            child: Opacity(
                              opacity: fade,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration: _quiet
                                    ? Duration.zero
                                    : const Duration(milliseconds: 540),
                                curve: Curves.easeOutCubic,
                                builder: (_, amount, child) =>
                                    Transform.translate(
                                      offset: Offset(
                                        (1 - i) * gap * (1 - amount),
                                        30 * (1 - amount),
                                      ),
                                      child: Transform.rotate(
                                        angle: (i - 1) * .105 * amount,
                                        child: child,
                                      ),
                                    ),
                                child: _Choice(
                                  i,
                                  quiet: _quiet,
                                  label: zh
                                      ? ['月亮', '星環', '太陽'][i]
                                      : ['Moon', 'Saturn', 'Sun'][i],
                                  onTap: () => _draw(i),
                                ),
                              ),
                            ),
                          ),
                      if (item != null) ...[
                        Positioned.fromRect(
                          key: ValueKey(item.id),
                          rect: Rect.lerp(
                            Rect.fromCenter(
                              center:
                                  center +
                                  Offset(
                                    (_picked! - 1) * gap,
                                    width * (_picked == 1 ? -.06 : .06),
                                  ),
                              width: width,
                              height: width * 1.6,
                            ),
                            result,
                            rise,
                          )!,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, .00085)
                              ..rotateZ((_picked! - 1) * .105 * (1 - rise))
                              ..rotateY(pi * (flip < .5 ? flip : flip - 1)),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: PosterInk.sky,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: tint.withValues(
                                      alpha: .18 + .28 * sin(pi * flip),
                                    ),
                                    blurRadius: 45,
                                    spreadRadius: 3,
                                  ),
                                ],
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Offstage(
                                    offstage: flip < .5,
                                    child: Semantics(
                                      button: true,
                                      label: title,
                                      child: GestureDetector(
                                        onTap: t == 1
                                            ? () => openCoverGallery(
                                                context,
                                                [item],
                                                item,
                                                _open,
                                              )
                                            : null,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          child: poster,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (flip < .5)
                                    CustomPaint(painter: PosterPrint(_picked!)),
                                  if (flip >= .5)
                                    IgnorePointer(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: tint,
                                            width: 1.3,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (show > 0)
                          Positioned(
                            top: result.bottom + 4,
                            left: 12,
                            right: 12,
                            height: bottom,
                            child: IgnorePointer(
                              ignoring: show < 1,
                              child: Opacity(
                                opacity: show,
                                child: _actions(l, item, title, compact, tint),
                              ),
                            ),
                          ),
                      ],
                    ],
                    Positioned(
                      top: 6,
                      right: 6,
                      child: IconButton.filled(
                        onPressed: () => Navigator.pop(context),
                        tooltip: l.close,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black38,
                          foregroundColor: PosterInk.paper,
                        ),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _Choice extends StatefulWidget {
  final int index;
  final bool quiet;
  final String label;
  final VoidCallback onTap;
  const _Choice(
    this.index, {
    required this.quiet,
    required this.label,
    required this.onTap,
  });
  @override
  State<_Choice> createState() => _ChoiceState();
}

class _ChoiceState extends State<_Choice> {
  bool hover = false, focus = false;
  @override
  Widget build(BuildContext context) {
    final active = hover || focus;
    return Semantics(
      label: widget.label,
      button: true,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (v) => setState(() => hover = v),
        onFocusChange: (v) => setState(() => focus = v),
        child: AnimatedContainer(
          duration: widget.quiet
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(
            0,
            active && !widget.quiet ? -13 : 0,
            0,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: active
                    ? PosterInk.gold.withValues(alpha: .32)
                    : Colors.black54,
                blurRadius: active ? 32 : 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: RepaintBoundary(
            child: CustomPaint(painter: PosterPrint(widget.index)),
          ),
        ),
      ),
    );
  }
}
