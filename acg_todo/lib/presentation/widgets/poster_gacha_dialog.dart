import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:acg_todo/core/l10n/locale_settings.dart';
import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_typography.dart';
import 'package:acg_todo/core/utils/item_display.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/domain/services/gacha_rarity.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/home/home_hero_pool.dart';
import 'package:acg_todo/presentation/providers/daily_goal_provider.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';
import 'package:acg_todo/presentation/widgets/poster_image_widget.dart';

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
    transitionDuration: const Duration(milliseconds: 220),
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

class _PosterGachaDialogState extends ConsumerState<PosterGachaDialog> {
  final _rng = Random();
  late ConfettiController _confetti;
  Timer? _timer;
  int _rollStep = 0;
  bool _rolling = true;
  Item? _display;
  Item? _result;
  GachaRarity? _rarity;

  List<Item> get _pool {
    final withArt = widget.items
        .where((i) => i.posterUrl != null && i.posterUrl!.isNotEmpty)
        .toList();
    if (withArt.isNotEmpty) return withArt;
    return List<Item>.from(widget.items);
  }

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(
      duration: const Duration(milliseconds: 1800),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _startRoll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confetti.dispose();
    super.dispose();
  }

  void _startRoll() {
    final pool = _pool;
    if (pool.isEmpty) {
      setState(() {
        _rolling = false;
        _result = null;
      });
      return;
    }
    _timer?.cancel();
    setState(() {
      _rolling = true;
      _result = null;
      _rarity = null;
      _rollStep = 0;
      _display = pool[_rng.nextInt(pool.length)];
    });
    _scheduleNext(pool, 50);
  }

  void _scheduleNext(List<Item> pool, int delayMs) {
    _timer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      _rollStep++;
      final nextDelay = (50 + _rollStep * 18).clamp(50, 320);
      if (_rollStep >= 18) {
        final result = pool[_rng.nextInt(pool.length)];
        final rarity = rollGachaRarity(_rng);
        setState(() {
          _rolling = false;
          _display = result;
          _result = result;
          _rarity = rarity;
        });
        _confetti.play();
        return;
      }
      setState(() => _display = pool[_rng.nextInt(pool.length)]);
      _scheduleNext(pool, nextDelay);
    });
  }

  Color get _rarityColor {
    final r = _rarity;
    if (r == null) return AppColors.accent;
    return Color(gachaRarityArgb(r));
  }

  Future<void> _setAsHomeHero(Item item) async {
    await ref.read(goalSettingsStoreProvider).pinHomeHero(item.id);
    ref.read(dailyGoalTickProvider.notifier).state++;
    if (!mounted) return;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s2t = ref.watch(goalSettingsStoreProvider).titleSimpToTrad;
    final shown = _display;
    final color = shown != null
        ? AppColors.getTypeColor(shown.type)
        : AppColors.accent;
    final title = shown != null
        ? displayTitle(shown.title, simpToTrad: s2t)
        : '';

    // Immersive 2:3 stage — reserve enough chrome so action buttons never
    // sit under the poster (result Wrap can be 1–2 rows ≈ 100–120px).
    final screen = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    // title+subtitle+gaps ≈ 56; gap under card 28; actions 2 rows ≈ 108; bottom 16
    final chrome = _rolling ? 140.0 : 220.0;
    final size = gachaPosterSize(
      screenWidth: screen.width,
      screenHeight: screen.height,
      chromeHeight: chrome + pad.vertical,
    );
    final cardW = size.width;
    final cardH = size.height;

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _rolling
                      ? l10n.gachaRolling
                      : (_rarity == GachaRarity.ssr
                            ? l10n.gachaSsrTitle
                            : l10n.gachaGotIt),
                  style: AppTypography.title.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _rarity == null
                      ? l10n.gachaFunOnly
                      : l10n.gachaRarityLine(
                          _rarity!.label,
                          gachaFlavorL10n(l10n, _rarity!.name),
                        ),
                  style: AppTypography.micro.copyWith(
                    color: _rarity == null ? Colors.white70 : _rarityColor,
                  ),
                ),
                const SizedBox(height: 14),
                // Clip so confetti/shadow cannot paint over the button row.
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.hardEdge,
                  children: [
                    // No scale > 1.0: AnimatedScale used to overflow into buttons.
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      width: cardW,
                      height: cardH,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _result != null ? _rarityColor : Colors.white24,
                          width: _result != null
                              ? (1.5 + (_rarity?.weight ?? 1) * 0.7)
                              : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (_result != null ? _rarityColor : Colors.black)
                                .withValues(
                                  alpha: _result != null ? 0.55 : 0.4,
                                ),
                            blurRadius: _result != null
                                ? 20.0 + (_rarity?.weight ?? 1) * 6
                                : 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (shown != null)
                              TweenAnimationBuilder<double>(
                                key: ValueKey(
                                  'gacha_blur_${shown.id}_$_rolling',
                                ),
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOut,
                                // Rolling: constant motion blur; reveal: 6→0 收斂。
                                tween: Tween(begin: 6, end: _rolling ? 4 : 0),
                                builder: (context, blur, child) {
                                  if (blur < 0.2) return child!;
                                  return ImageFiltered(
                                    imageFilter: ui.ImageFilter.blur(
                                      sigmaX: blur,
                                      sigmaY: blur,
                                    ),
                                    child: child!,
                                  );
                                },
                                child: PosterImageWidget(
                                  key: ValueKey('gacha_${shown.id}_$_rollStep'),
                                  posterUrl: shown.posterUrl,
                                  type: shown.type,
                                  fit: BoxFit.cover,
                                ),
                              )
                            else
                              const ColoredBox(color: Color(0xFF2C2416)),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: 72,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.85),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (shown != null && !_rolling)
                              Positioned(
                                left: 10,
                                right: 10,
                                bottom: 10,
                                child: Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.cardTitle.copyWith(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            if (_rarity != null && !_rolling)
                              Positioned(
                                top: 10,
                                right: 10,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: _rarityColor.withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _rarityColor.withValues(
                                          alpha: 0.5,
                                        ),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    child: Text(
                                      _rarity!.label,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 13,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      child: ConfettiWidget(
                        confettiController: _confetti,
                        blastDirectionality: BlastDirectionality.explosive,
                        shouldLoop: false,
                        numberOfParticles:
                            _rarity == GachaRarity.ssr ? 40 : 24,
                        maxBlastForce: _rarity == GachaRarity.ssr ? 28 : 22,
                        minBlastForce: 6,
                        emissionFrequency: 0.06,
                        gravity: 0.18,
                        colors: [
                          color,
                          _rarityColor,
                          AppColors.lightNovel,
                          AppColors.success,
                          const Color(0xFFE8B86D),
                        ],
                      ),
                    ),
                  ],
                ),
                // Explicit gap: buttons must never crowd the poster.
                const SizedBox(height: 28),
                if (_rolling)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white70,
                      ),
                    ),
                  )
                else if (_result != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: _startRoll,
                          icon: const Icon(Icons.casino, size: 18),
                          label: Text(l10n.gachaAgain),
                        ),
                        FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white24,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            final item = _result!;
                            Navigator.of(context).pop();
                            widget.onOpenItem(item);
                          },
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: Text(l10n.gachaOpenItem),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => _setAsHomeHero(_result!),
                          icon: const Icon(Icons.image_outlined, size: 18),
                          label: Text(l10n.gachaSetHomeHero),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white70,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.close),
                        ),
                      ],
                    ),
                  )
                else
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.close),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
