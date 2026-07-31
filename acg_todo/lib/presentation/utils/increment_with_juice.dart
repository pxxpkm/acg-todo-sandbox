import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/providers/play_combo_provider.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';
import 'package:acg_todo/presentation/widgets/motion/progress_hit_fx.dart';

/// Shared +1 path: mutate progress, optional fun juice.
///
/// When fun mode is off / reduce-motion / no Overlay → short SnackBar only.
Future<void> incrementWithJuice(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  await ref.read(itemsNotifierProvider.notifier).incrementProgress(item.id);
  if (!context.mounted) return;

  final updated = ref
      .read(itemsNotifierProvider)
      .where((i) => i.id == item.id)
      .firstOrNull;
  final progressLabel = updated != null
      ? '${updated.currentUnits}/${updated.totalUnits ?? '?'} ${updated.unitLabel}'
      : '+1';
  final fun = ref.read(goalSettingsStoreProvider).funMode;
  final color = AppColors.getTypeColor(item.type);

  if (!fun) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.title} → $progressLabel'),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  final combo = ref.read(playComboProvider.notifier).registerHit();
  final shown = showProgressHitFx(
    context,
    label: '+1',
    sublabel: progressLabel,
    color: color,
    combo: combo,
  );

  if (!shown && context.mounted) {
    final comboBit = combo >= 2 ? '  ·  COMBO ×$combo' : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.title} → $progressLabel$comboBit'),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Juice only (no mutate) — for detail page which uses [updateProgress] +1.
void playProgressJuice(
  BuildContext context,
  WidgetRef ref, {
  required Item item,
  required String progressLabel,
}) {
  final fun = ref.read(goalSettingsStoreProvider).funMode;
  final color = AppColors.getTypeColor(item.type);

  if (!fun) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(progressLabel),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  final combo = ref.read(playComboProvider.notifier).registerHit();
  final shown = showProgressHitFx(
    context,
    label: '+1',
    sublabel: progressLabel,
    color: color,
    combo: combo,
  );

  if (!shown && context.mounted) {
    final comboBit = combo >= 2 ? '  ·  COMBO ×$combo' : '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$progressLabel$comboBit'),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
