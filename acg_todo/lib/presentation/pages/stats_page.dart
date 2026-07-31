import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:acg_todo/core/l10n/locale_settings.dart';
import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_scaffold.dart';
import 'package:acg_todo/core/theme/app_shadows.dart';
import 'package:acg_todo/core/theme/app_typography.dart';
import 'package:acg_todo/data/local/goal_settings_store.dart';
import 'package:acg_todo/domain/entities/item_category.dart';
import 'package:acg_todo/domain/services/multi_goal_service.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/daily_goal_provider.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(itemsNotifierProvider);
    final snap = ref.watch(multiGoalProvider);
    final store = ref.watch(goalSettingsStoreProvider);

    final total = items.length;
    final completed = items.where((i) => i.completedAt != null).length;
    final inProgress = items.where((i) => i.status == 'in_progress').length;

    final byCategory = <String, int>{};
    for (final c in ItemCategory.values) {
      byCategory[c.storageKey] = items
          .where((i) => i.type == c.storageKey)
          .length;
    }

    return AppScaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.pop(),
                  ),
                  Text(
                    l10n.stats,
                    style: AppTypography.display.copyWith(fontSize: 22),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                children: [
                  Row(
                    children: [
                      _SummaryCard(
                        label: l10n.all,
                        value: '$total',
                        color: AppColors.inkPrimary,
                      ),
                      const SizedBox(width: 12),
                      _SummaryCard(
                        label: l10n.statusInProgress,
                        value: '$inProgress',
                        color: AppColors.manga,
                      ),
                      const SizedBox(width: 12),
                      _SummaryCard(
                        label: l10n.statusCompleted,
                        value: '$completed',
                        color: AppColors.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.goalProgress,
                    style: AppTypography.title.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.goalProgressHint,
                    style: AppTypography.micro.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _GoalProgressSection(periods: snap.periods),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _confirmReset(
                        context,
                        ref,
                        title: l10n.resetAllGoalsTitle,
                        body: l10n.resetAllGoalsBody,
                        onConfirm: () => store.clearAllProgressDays(),
                      ),
                      icon: const Icon(Icons.restart_alt, size: 18),
                      label: Text(l10n.resetAll),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.danger,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.categoryDistribution,
                    style: AppTypography.title.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  if (total > 0)
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sections: _pieSections(byCategory, total),
                          centerSpaceRadius: 40,
                          sectionsSpace: 2,
                        ),
                      ),
                    )
                  else
                    _emptyChart(l10n),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: ItemCategory.values.map((c) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: c.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${c.label} (${byCategory[c.storageKey]})',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.inkSecondary,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.last14Days,
                    style: AppTypography.title.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 160,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        barGroups: _progressBarGroups(store),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                if (i < 0 || i > 13) {
                                  return const SizedBox.shrink();
                                }
                                final d = DateTime.now().subtract(
                                  Duration(days: 13 - i),
                                );
                                return Text(
                                  '${d.month}/${d.day}',
                                  style: AppTypography.micro.copyWith(
                                    color: AppColors.inkMuted,
                                    fontSize: 9,
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _pieSections(
    Map<String, int> byCategory,
    int total,
  ) {
    return ItemCategory.values.map((c) {
      final count = byCategory[c.storageKey] ?? 0;
      final pct = total > 0 ? (count / total * 100) : 0.0;
      return PieChartSectionData(
        value: count.toDouble(),
        title: count > 0 ? '${pct.toInt()}%' : '',
        color: c.color,
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<BarChartGroupData> _progressBarGroups(GoalSettingsStore store) {
    final now = DateTime.now();
    return List.generate(14, (i) {
      final d = now.subtract(Duration(days: 13 - i));
      final units = store.unitsForDayKey(store.dayKey(d));
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: units.toDouble(),
            color: AppColors.accent,
            width: 10,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    });
  }

  Widget _emptyChart(AppLocalizations l10n) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 48,
              color: AppColors.inkMuted.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.statsEmpty,
              style: AppTypography.caption.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalProgressSection extends ConsumerWidget {
  final List<GoalPeriodProgress> periods;

  const _GoalProgressSection({required this.periods});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final store = ref.watch(goalSettingsStoreProvider);
    final visible = periods.where((p) => p.enabled).toList();
    if (visible.isEmpty) {
      return Text(l10n.goalsNotEnabled, style: AppTypography.caption);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.paperElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          for (final p in visible) ...[
            Builder(
              builder: (context) {
                final label = goalPeriodLabel(
                  l10n,
                  p.id,
                  rollingDays: store.rollingDays,
                );
                return _GoalPeriodRow(
                  period: p,
                  label: label,
                  onReset: () => _confirmReset(
                    context,
                    ref,
                    title: l10n.resetPeriodTitle(label),
                    body: l10n.resetPeriodBody(label),
                    onConfirm: () => _resetPeriod(store, p.id),
                  ),
                );
              },
            ),
            if (p != visible.last)
              Divider(height: 16, color: AppColors.divider),
          ],
        ],
      ),
    );
  }

  Future<void> _resetPeriod(GoalSettingsStore store, String id) async {
    switch (id) {
      case 'day':
        await store.clearTodayProgress();
      case 'rolling':
        await store.clearRollingProgress(store.rollingDays);
      case 'month':
        await store.clearMonthProgress();
      case 'year':
        await store.clearYearProgress();
    }
  }
}

class _GoalPeriodRow extends StatelessWidget {
  final GoalPeriodProgress period;
  final String label;
  final VoidCallback onReset;

  const _GoalPeriodRow({
    required this.period,
    required this.label,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = period.isComplete ? AppColors.success : AppColors.accent;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '${period.current}',
                    style: AppTypography.title.copyWith(
                      fontSize: 20,
                      color: color,
                      height: 1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    ' / ${period.target}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    period.isComplete
                        ? l10n.done
                        : '${(period.progress * 100).round()}%',
                    style: AppTypography.micro.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: period.progress.clamp(0.0, 1.0),
                  minHeight: 5,
                  backgroundColor: AppColors.divider,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.resetPeriodTooltip(label),
          onPressed: period.current > 0 ? onReset : null,
          icon: Icon(
            Icons.restart_alt_rounded,
            color: period.current > 0
                ? AppColors.inkSecondary
                : AppColors.inkMuted.withValues(alpha: 0.35),
          ),
        ),
      ],
    );
  }
}

Future<void> _confirmReset(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String body,
  required Future<void> Function() onConfirm,
}) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          child: Text(l10n.reset),
        ),
      ],
    ),
  );
  if (ok != true) return;
  await onConfirm();
  ref.invalidate(multiGoalProvider);
  ref.read(dailyGoalTickProvider.notifier).state++;
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(l10n.goalsResetDone),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(milliseconds: 1000),
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.paperElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.25)),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
