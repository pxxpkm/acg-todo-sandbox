import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:acg_todo/core/l10n/locale_settings.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';

Future<void> showEditTotalUnitsDialog(
  BuildContext context,
  WidgetRef ref, {
  required Item item,
}) async {
  final controller = TextEditingController(
    text: item.totalUnits != null && item.totalUnits! > 0
        ? '${item.totalUnits}'
        : '',
  );
  final result = await showDialog<int?>(
    context: context,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      final unit = displayUnitLabel(l10n, item.unitLabel);
      return AlertDialog(
        title: Text(l10n.setTotalUnitsTitle(unit)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.totalHintEmptyUnknown,
            suffixText: unit,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, -1),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final t = controller.text.trim();
              if (t.isEmpty) {
                Navigator.pop(ctx, 0);
              } else {
                Navigator.pop(ctx, int.tryParse(t));
              }
            },
            child: Text(l10n.save),
          ),
        ],
      );
    },
  );
  controller.dispose();
  if (result == null || result == -1) return;
  final total = result == 0 ? null : result;
  if (total != null && total < 0) return;
  await ref.read(itemsNotifierProvider.notifier).setTotalUnits(item.id, total);
}
