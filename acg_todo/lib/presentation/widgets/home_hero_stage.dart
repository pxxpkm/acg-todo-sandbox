import 'dart:math' as math;
import 'dart:ui' as ui;
import 'cover_gallery.dart';
import 'poster_image_widget.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:acg_todo/core/l10n/locale_settings.dart';
import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_typography.dart';
import 'package:acg_todo/core/utils/item_display.dart';
import 'package:acg_todo/core/utils/poster_url.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/home/home_hero_pool.dart';
import 'package:acg_todo/presentation/providers/daily_goal_provider.dart';
import 'package:acg_todo/presentation/providers/notification_providers.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';
import 'package:acg_todo/presentation/widgets/home_goal_card.dart';
import 'package:acg_todo/presentation/widgets/home_hero_cover_flow.dart';
import 'package:acg_todo/presentation/widgets/motion/theme_particles.dart';
import 'package:acg_todo/presentation/widgets/poster_gacha_dialog.dart';

/// Immersive homepage hero: near-fullscreen 2:3 poster + overlay CTAs.
///
/// Arrows / swipe / ←→ cycle the hero pool (session browse). 「固定」writes
/// home-hero settings only — never pin tiers.
class HomeHeroStage extends ConsumerStatefulWidget {
  final List<Item> items;
  final void Function(Item item) onOpenItem;
  final void Function(Item item)? onIncrement;

  const HomeHeroStage({
    super.key,
    required this.items,
    required this.onOpenItem,
    this.onIncrement,
  });

  @override
  ConsumerState<HomeHeroStage> createState() => _HomeHeroStageState();
}

class _HomeHeroStageState extends ConsumerState<HomeHeroStage> {
  /// When true, arrows overrode the resolved (daily/pinned) hero for this session.
  bool _userBrowsing = false;
  String? _shownId;
  String? _lastPrecacheAroundId;
  final _focusNode = FocusNode(debugLabel: 'home_hero');

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomeHeroStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_userBrowsing || _shownId == null) return;
    final pool = buildHeroPool(widget.items);
    if (!pool.any((i) => i.id == _shownId)) {
      _userBrowsing = false;
      _shownId = null;
    }
  }

  Item? _resolveHero(List<Item> pool) {
    final store = ref.read(goalSettingsStoreProvider);
    final mode = store.homeHeroMode;
    if (mode == 'off') return null;
    if (pool.isEmpty) return null;

    if (mode == 'pinned') {
      final id = store.homeHeroItemId;
      if (id != null) {
        final found = pool.where((i) => i.id == id).firstOrNull;
        if (found != null) return found;
      }
    }

    final day = store.dayKey();
    final seed = day.hashCode ^ pool.length;
    return pool[math.Random(seed).nextInt(pool.length)];
  }

  /// Pure display pick — no state writes (safe in build).
  Item? _displayHero(List<Item> pool) {
    if (pool.isEmpty) return null;

    if (_userBrowsing && _shownId != null) {
      final idx = pool.indexWhere((i) => i.id == _shownId);
      if (idx >= 0) return pool[idx];
    }

    return _resolveHero(pool);
  }

  void _step(int delta, List<Item> pool, Item current) {
    if (pool.length < 2) return;
    var idx = pool.indexWhere((i) => i.id == current.id);
    if (idx < 0) idx = 0;
    final safe = heroStepIndex(idx, delta, pool.length);
    setState(() {
      _userBrowsing = true;
      _shownId = pool[safe].id;
      _lastPrecacheAroundId = null; // force re-warm after step
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _precacheNeighbors(pool, safe);
    });
  }

  /// Warm adjacent posters so arrow / swipe feels instant.
  void _precacheNeighbors(List<Item> pool, int index) {
    if (pool.length < 2 || !mounted) return;
    final aroundId = pool[index.clamp(0, pool.length - 1)].id;
    if (_lastPrecacheAroundId == aroundId) return;
    _lastPrecacheAroundId = aroundId;
    for (final delta in const [-1, 1]) {
      final i = heroStepIndex(index, delta, pool.length);
      final raw = pool[i].posterUrl;
      final url = normalizePosterUrl(raw);
      if (url == null || url.startsWith('data:')) continue;
      final loadUrl = kIsWeb ? toProxyUrl(url) : url;
      // Fire-and-forget; ignore failures (offline / CORS).
      precacheImage(NetworkImage(loadUrl), context).ignore();
    }
  }

  Future<void> _togglePinHero(Item item) async {
    final store = ref.read(goalSettingsStoreProvider);
    final isPinned =
        store.homeHeroMode == 'pinned' && store.homeHeroItemId == item.id;
    if (isPinned) {
      await store.setHomeHeroMode('daily');
    } else {
      await store.pinHomeHero(item.id);
      setState(() {
        _userBrowsing = false;
        _shownId = item.id;
      });
    }
    ref.read(dailyGoalTickProvider.notifier).state++;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isPinned ? l10n.heroUnpinnedDaily : l10n.heroPinnedSnack(item.title),
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  /// Cover-flow stage size (width × total height including chrome).
  ///
  /// - **16:9 / wide**: width-first so the centre 2:3 poster uses most of the
  ///   column (old height-cap left huge empty side margins).
  /// - **Phone**: slightly taller flow; centre fraction ~0.72.
  /// Chrome sits under the carousel (not over art).
  static ({double w, double flowH, double chromeH, double totalH}) _stageSize({
    required double maxWidth,
    required double viewportHeight,
    required EdgeInsets pad,
    required bool canNav,
  }) {
    final shortPhone = viewportHeight < 700;
    final landscapeWide = maxWidth > viewportHeight * 1.15;

    final availH = (viewportHeight - pad.top - pad.bottom - 48).clamp(
      240.0,
      viewportHeight,
    );
    // Aggressive centre poster; chrome still sits under the flow.
    final maxFlowH = landscapeWide
        ? math.min(availH * 0.74, 720.0)
        : shortPhone
        ? math.min(availH * 0.70, 500.0)
        : math.min(availH * 0.78, 640.0);

    final maxW = (maxWidth - 4).clamp(260.0, 1200.0);
    // Larger centre fraction → bigger poster; sides still peek a little.
    final f = canNav
        ? (shortPhone ? 0.76 : (landscapeWide ? 0.70 : 0.72))
        : 0.84;

    double stageW;
    double flowH;
    double centreW;

    if (landscapeWide) {
      // Width-first: fill the row, grow poster until height budget hits.
      stageW = maxW;
      centreW = stageW * f;
      flowH = centreW * 1.5;
      if (flowH > maxFlowH) {
        flowH = maxFlowH;
        centreW = flowH / 1.5;
        // Keep stage as wide as needed for that centre (still up to maxW).
        stageW = (centreW / f).clamp(260.0, maxW);
      }
    } else {
      // Portrait / phone: height-first, then fit width.
      flowH = maxFlowH;
      centreW = flowH / 1.5;
      stageW = (centreW / f).clamp(260.0, maxW);
      if (stageW >= maxW - 0.5) {
        stageW = maxW;
        centreW = stageW * f;
        flowH = centreW * 1.5;
        if (flowH > maxFlowH) {
          flowH = maxFlowH;
          centreW = flowH / 1.5;
          stageW = (centreW / f).clamp(260.0, maxW);
        }
      }
    }

    final chromeH = shortPhone ? 146.0 : 156.0;
    return (w: stageW, flowH: flowH, chromeH: chromeH, totalH: flowH + chromeH);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.watch(dailyGoalTickProvider);
    final store = ref.watch(goalSettingsStoreProvider);
    final s2t = store.titleSimpToTrad;
    final pool = buildHeroPool(widget.items);
    final hero = _displayHero(pool);
    final heroIndex = hero == null ? 0 : heroIndexOf(pool, hero.id);
    final unread = ref.watch(unreadNotificationsCountProvider);
    final canNav = pool.length > 1 && hero != null;
    final isHeroPinned =
        hero != null &&
        store.homeHeroMode == 'pinned' &&
        store.homeHeroItemId == hero.id;

    if (store.homeHeroMode == 'off' && pool.isEmpty) {
      return const SizedBox.shrink();
    }

    final viewportH = MediaQuery.sizeOf(context).height;
    final pad = MediaQuery.paddingOf(context);

    if (hero == null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final size = _stageSize(
            maxWidth: constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width,
            viewportHeight: viewportH,
            pad: pad,
            canNav: false,
          );
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: SizedBox(
              height: size.totalH.clamp(220.0, 420.0),
              child: _EmptyHero(
                onSearch: () => context.push('/search'),
                onGacha: pool.isEmpty
                    ? null
                    : () => showPosterGachaDialog(
                        context,
                        items: widget.items,
                        onOpenItem: widget.onOpenItem,
                      ),
              ),
            ),
          );
        },
      );
    }

    final title = displayTitle(hero.title, simpToTrad: s2t);
    final accent = AppColors.getTypeColor(hero.type);

    // Precache neighbors once per displayed id (after frame).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _precacheNeighbors(pool, heroIndex);
    });

    final stage = LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final size = _stageSize(
          maxWidth: maxW,
          viewportHeight: viewportH,
          pad: pad,
          canNav: canNav,
        );
        final vf = canNav
            ? (maxW < 480 ? 0.76 : (maxW > viewportH * 1.15 ? 0.70 : 0.72))
            : 0.84;

        return Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
          child: Center(
            child: SizedBox(
              width: size.w,
              height: size.totalH,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Carousel band only — chrome is below so art is not covered.
                  SizedBox(
                    height: size.flowH,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: size.w * 0.28,
                          right: size.w * 0.28,
                          bottom: 4,
                          height: 36,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.28),
                                  blurRadius: 36,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: HeroCoverFlow(
                            pool: pool,
                            index: heroIndex,
                            viewportFraction: vf,
                            onIndexChanged: (i) {
                              if (i < 0 || i >= pool.length) return;
                              setState(() {
                                _userBrowsing = true;
                                _shownId = pool[i].id;
                                _lastPrecacheAroundId = null;
                              });
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) _precacheNeighbors(pool, i);
                              });
                            },
                            onOpenCenter: (item) => openCoverGallery(
                              context,
                              pool,
                              item,
                              widget.onOpenItem,
                            ),
                            onLongPressCenter: widget.onOpenItem,
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: ThemeParticles(
                              enabled: store.funMode && store.funParticles,
                              packId: AppColors.currentPack.id,
                            ),
                          ),
                        ),
                        const Positioned(
                          top: 8,
                          left: 8,
                          child: HomeGoalPill(),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Material(
                            color: Colors.black.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              onTap: () => context.push('/notifications'),
                              borderRadius: BorderRadius.circular(999),
                              child: Padding(
                                padding: const EdgeInsets.all(9),
                                child: Badge(
                                  isLabelVisible: unread > 0,
                                  smallSize: 8,
                                  child: const Icon(
                                    Icons.notifications_outlined,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (canNav) ...[
                          Positioned(
                            left: 2,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: _HeroNavButton(
                                icon: Icons.chevron_left_rounded,
                                tooltip: l10n.prevPoster,
                                onTap: () => _step(-1, pool, hero),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 2,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: _HeroNavButton(
                                icon: Icons.chevron_right_rounded,
                                tooltip: l10n.nextPoster,
                                onTap: () => _step(1, pool, hero),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Chrome under art (not painted over posters → no face crop)
                  SizedBox(
                    height: size.chromeH,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.title.copyWith(
                                  color: AppColors.inkPrimary,
                                  fontSize: maxW < 480 ? 18 : 23,
                                  height: 1.28,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${(heroIndex + 1).toString().padLeft(2, "0")}  /  ${pool.length}      ·      ${hero.currentUnits} / ${hero.totalUnits ?? "?"} ${displayUnitLabel(l10n, hero.unitLabel)}',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.inkSecondary,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _HeroBtn(
                                      filled: false,
                                      icon: Icons.casino_outlined,
                                      label: l10n.posterGacha,
                                      onTap: () => showPosterGachaDialog(
                                        context,
                                        items: widget.items,
                                        onOpenItem: widget.onOpenItem,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _HeroBtn(
                                      filled: false,
                                      icon: Icons.info_outline_rounded,
                                      label: l10n.details,
                                      onTap: () => widget.onOpenItem(hero),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _HeroBtn(
                                    filled: isHeroPinned,
                                    icon: isHeroPinned
                                        ? Icons.push_pin
                                        : Icons.push_pin_outlined,
                                    label: isHeroPinned
                                        ? l10n.heroPinned
                                        : l10n.pinHero,
                                    compact: true,
                                    onTap: () => _togglePinHero(hero),
                                  ),
                                  if (widget.onIncrement != null) ...[
                                    const SizedBox(width: 8),
                                    _HeroBtn(
                                      filled: false,
                                      icon: Icons.add,
                                      label: l10n.plusOne,
                                      compact: true,
                                      onTap: () => widget.onIncrement!(hero),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    final display = ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.white,
                    Colors.white,
                    Colors.transparent,
                  ],
                  stops: [0, .26, .55, .88],
                ).createShader(bounds),
                blendMode: BlendMode.dstIn,
                child: Opacity(
                  opacity: .24,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 55, sigmaY: 55),
                    child: PosterImageWidget(
                      key: ValueKey(hero.id),
                      posterUrl: hero.posterUrl,
                      type: hero.type,
                    ),
                  ),
                ),
              ),
            ),
          ),
          stage,
        ],
      ),
    );
    if (!canNav) return display;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _step(-1, pool, hero),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _step(1, pool, hero),
      },
      child: Focus(focusNode: _focusNode, autofocus: true, child: display),
    );
  }
}

class _HeroNavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeroNavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.42),
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}

class _HeroBtn extends StatelessWidget {
  final bool filled;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool compact;

  const _HeroBtn({
    required this.filled,
    required this.icon,
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.inkPrimary),
        if (!compact) ...[
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.inkPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ] else ...[
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.inkPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );

    return Material(
      color: filled
          ? AppColors.accent
          : AppColors.inkPrimary.withValues(alpha: 0.065),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 7 : 4,
            vertical: 10,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _EmptyHero extends StatelessWidget {
  final VoidCallback onSearch;
  final VoidCallback? onGacha;

  const _EmptyHero({required this.onSearch, this.onGacha});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppColors.paperElevated,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          Icon(
            Icons.auto_awesome,
            size: 44,
            color: AppColors.accent.withValues(alpha: 0.75),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.libraryEmptyTitle,
            style: AppTypography.title.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.heroEmptyHint,
            style: AppTypography.caption,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: onSearch, child: Text(l10n.searchAndAdd)),
          if (onGacha != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onGacha,
              icon: const Icon(Icons.casino_outlined, size: 18),
              label: Text(l10n.posterGacha),
            ),
          ],
        ],
      ),
    );
  }
}
