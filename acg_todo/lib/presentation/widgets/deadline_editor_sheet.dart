import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/domain/services/reminder_types.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/daily_goal_provider.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';

/// Pick deadline date and optional remind mode for an item.
Future<void> showDeadlineEditor(
  BuildContext context,
  WidgetRef ref, {
  required String itemId,
  DateTime? currentDeadline,
  String remindMode = 'global',
  String? customOffsets,
}) async {
  final store = ref.read(goalSettingsStoreProvider);
  final global = store.deadlineReminderDays;

  DateTime? deadline = currentDeadline;
  var mode = remindMode;
  var selected = ReminderTypes.parseOffsets(
    customOffsets,
    fallback: global,
  ).toSet();

  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paperElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      return StatefulBuilder(
        builder: (ctx, setModal) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.deadlineRemindTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event),
                  title: Text(
                    deadline == null
                        ? l10n.noDeadline
                        : '${deadline!.year}/${deadline!.month}/${deadline!.day}',
                  ),
                  trailing: TextButton(
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: deadline ?? now,
                        firstDate: DateTime(now.year - 1),
                        lastDate: DateTime(now.year + 5),
                      );
                      if (picked != null) {
                        setModal(() => deadline = picked);
                      }
                    },
                    child: Text(deadline == null ? l10n.pick : l10n.change),
                  ),
                ),
                if (deadline != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => setModal(() => deadline = null),
                      child: Text(l10n.clearDeadline),
                    ),
                  ),
                const Divider(),
                Text(
                  l10n.remindDaysLeft,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                RadioGroup<String>(
                  groupValue: mode,
                  onChanged: (v) => setModal(() => mode = v!),
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        dense: true,
                        title: Text(
                          l10n.useGlobalRemind(
                            store.deadlineReminderDays.join(', '),
                          ),
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: 'global',
                      ),
                      RadioListTile<String>(
                        dense: true,
                        title: Text(
                          l10n.customRemindDays,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: 'custom',
                      ),
                      if (mode == 'custom')
                        Wrap(
                          spacing: 6,
                          children: [
                            for (final d in [14, 7, 5, 3, 2, 1, 0])
                              FilterChip(
                                label: Text(
                                  d == 0
                                      ? l10n.notifDayZero
                                      : l10n.notifDaysN(d),
                                ),
                                selected: selected.contains(d),
                                onSelected: (on) {
                                  setModal(() {
                                    if (on) {
                                      selected.add(d);
                                    } else {
                                      selected.remove(d);
                                    }
                                  });
                                },
                              ),
                          ],
                        ),
                      RadioListTile<String>(
                        dense: true,
                        title: Text(
                          l10n.noRemindThisItem,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: 'off',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l10n.save),
                ),
              ],
            ),
          );
        },
      );
    },
  );

  if (result != true) return;

  await ref.read(itemsNotifierProvider.notifier).setDeadline(itemId, deadline);
  await ref
      .read(itemsNotifierProvider.notifier)
      .setDeadlineRemindMode(
        itemId,
        mode: mode,
        customOffsets: mode == 'custom'
            ? ReminderTypes.encodeOffsets(selected.toList())
            : null,
      );
  ref.read(dailyGoalTickProvider.notifier).state++;
}
