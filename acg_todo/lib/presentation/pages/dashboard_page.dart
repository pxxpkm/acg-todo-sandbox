import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_scaffold.dart';
import 'package:acg_todo/core/theme/app_typography.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/domain/entities/pin_tier.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/daily_goal_provider.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/utils/increment_with_juice.dart';
import 'package:acg_todo/presentation/widgets/continue_strip.dart';
import 'package:acg_todo/presentation/widgets/home_hero_stage.dart';
import 'package:acg_todo/presentation/widgets/storage_mode_banner.dart';

/// Gallery homepage: immersive poster (goal pill) → Up next strip.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.watch(dailyGoalTickProvider);
    final items = ref.watch(itemsNotifierProvider);
    final nextUp = _nextUpPool(items);

    return AppScaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StorageModeBanner(),
            Expanded(
              child: Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.only(bottom: 88),
                    children: [
                      const SizedBox(height: 4),
                      // 1. Immersive hero (poster + goal pill + CTAs)
                      HomeHeroStage(
                        items: items,
                        onOpenItem: (item) => context.push('/item/${item.id}'),
                        onIncrement: (item) => _onIncrement(context, ref, item),
                      ),
                      // 2. Single "Up next" stream (continue + pins)
                      if (nextUp.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 12, 6),
                          child: Row(
                            children: [
                              Text(
                                l10n.upNext,
                                style: AppTypography.title.copyWith(
                                  fontSize: 17,
                                  color: AppColors.inkPrimary,
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () => context.go('/library'),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.inkSecondary,
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: Text(l10n.library),
                              ),
                            ],
                          ),
                        ),
                        // Pin summary chips (compact, not dual board)
                        if (_pinCount(items) > 0)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: Wrap(
                              spacing: 8,
                              children: [
                                if (items.any(
                                  (i) => i.pinTier == PinTier.watching,
                                ))
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.push_pin,
                                      size: 16,
                                    ),
                                    label: Text(
                                      l10n.watchingCount(
                                        _countTier(items, PinTier.watching),
                                      ),
                                    ),
                                    onPressed: () =>
                                        context.push('/pin/watching'),
                                  ),
                                if (items.any(
                                  (i) => i.pinTier == PinTier.priority,
                                ))
                                  ActionChip(
                                    avatar: Icon(
                                      Icons.star,
                                      size: 16,
                                      color: AppColors.lightNovel,
                                    ),
                                    label: Text(
                                      l10n.priorityCount(
                                        _countTier(items, PinTier.priority),
                                      ),
                                    ),
                                    onPressed: () =>
                                        context.push('/pin/priority'),
                                  ),
                              ],
                            ),
                          ),
                        ContinueStrip(
                          items: nextUp,
                          onTap: (item) => context.push('/item/${item.id}'),
                          onIncrement: (item) =>
                              _onIncrement(context, ref, item),
                        ),
                      ] else if (items.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                          child: Text(
                            l10n.noInProgress,
                            style: AppTypography.caption,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Center(
                          child: TextButton(
                            onPressed: () => context.go('/library'),
                            child: Text(l10n.openLibrary),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                    ],
                  ),
                  // Celebration layer: fires once when today's goal completes.
                  const Align(
                    alignment: Alignment.topCenter,
                    child: _GoalConfettiLayer(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/search'),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        tooltip: l10n.addToShelf,
        child: const Icon(Icons.add),
      ),
    );
  }

  static int _countTier(List<Item> items, PinTier tier) =>
      items.where((i) => i.pinTier == tier).length;

  static int _pinCount(List<Item> items) =>
      items.where((i) => i.isPinned).length;

  /// Continue stream: recent progress first, then fill with pins.
  static List<Item> _nextUpPool(List<Item> items) {
    final seen = <String>{};
    final out = <Item>[];

    final recent = items.where((i) => i.status == 'in_progress').toList()
      ..sort((a, b) {
        final at = a.lastProgressAt ?? a.createdAt;
        final bt = b.lastProgressAt ?? b.createdAt;
        if (at == null && bt == null) return 0;
        if (at == null) return 1;
        if (bt == null) return -1;
        return bt.compareTo(at);
      });

    for (final i in recent) {
      if (seen.add(i.id)) out.add(i);
      if (out.length >= 10) return out;
    }

    final pins = items.where((i) => i.isPinned).toList()
      ..sort((a, b) {
        final tr = a.pinTier.sortRank.compareTo(b.pinTier.sortRank);
        if (tr != 0) return tr;
        return a.pinOrder.compareTo(b.pinOrder);
      });
    for (final i in pins) {
      if (seen.add(i.id)) out.add(i);
      if (out.length >= 10) break;
    }
    return out;
  }

  static Future<void> _onIncrement(
    BuildContext context,
    WidgetRef ref,
    Item item,
  ) =>
      incrementWithJuice(context, ref, item);
}

/// Confetti burst when the daily goal flips to complete *this session*
/// (no celebration on cold start when it's already done).
class _GoalConfettiLayer extends ConsumerStatefulWidget {
  const _GoalConfettiLayer();

  @override
  ConsumerState<_GoalConfettiLayer> createState() => _GoalConfettiLayerState();
}

class _GoalConfettiLayerState extends ConsumerState<_GoalConfettiLayer> {
  late final ConfettiController _controller;
  bool? _wasComplete;

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(multiGoalProvider);
    final day = snapshot.periods.where((p) => p.id == 'day').firstOrNull;
    final complete = day?.isComplete ?? false;

    final prev = _wasComplete;
    _wasComplete = complete;
    // Only celebrate a false→true transition after the first frame settles.
    if (prev == false && complete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.play();
      });
    }

    return IgnorePointer(
      child: ConfettiWidget(
        confettiController: _controller,
        blastDirectionality: BlastDirectionality.explosive,
        emissionFrequency: 0.06,
        numberOfParticles: 14,
        maxBlastForce: 14,
        minBlastForce: 5,
        gravity: 0.35,
        shouldLoop: false,
        colors: [
          AppColors.anime,
          AppColors.manga,
          AppColors.lightNovel,
          AppColors.game,
          AppColors.accent,
        ],
      ),
    );
  }
}
