import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/utils/score_utils.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/domain/entities/item_category.dart';
import 'package:acg_todo/domain/entities/pin_tier.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';
import 'package:acg_todo/presentation/widgets/tags_editor.dart';

Future<void> showItemEditorSheet(
  BuildContext context,
  WidgetRef ref, {
  required Item item,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paperElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _ItemEditorBody(itemId: item.id),
  );
}

class _ItemEditorBody extends ConsumerStatefulWidget {
  final String itemId;
  const _ItemEditorBody({required this.itemId});

  @override
  ConsumerState<_ItemEditorBody> createState() => _ItemEditorBodyState();
}

class _ItemEditorBodyState extends ConsumerState<_ItemEditorBody> {
  late TextEditingController _title;
  late TextEditingController _unit;
  late String _type;
  late String _status;
  late List<String> _tags;
  double? _userScore;
  bool _inited = false;

  @override
  void dispose() {
    if (_inited) {
      _title.dispose();
      _unit.dispose();
    }
    super.dispose();
  }

  void _ensureFrom(Item item) {
    if (_inited) return;
    _title = TextEditingController(text: item.title);
    _unit = TextEditingController(text: item.unitLabel);
    _type = item.type;
    _status = item.status;
    _tags = List<String>.from(item.tags);
    _userScore = item.userScore;
    _inited = true;
  }

  Future<void> _save() async {
    final notifier = ref.read(itemsNotifierProvider.notifier);
    final ok = await notifier.updateTitle(widget.itemId, _title.text);
    if (!ok) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).titleRequired)),
        );
      }
      return;
    }
    await notifier.updateType(widget.itemId, _type);
    await notifier.updateUnitLabel(widget.itemId, _unit.text);
    await notifier.setTags(widget.itemId, _tags);
    await notifier.setUserScore(widget.itemId, _userScore);
    await notifier.setStatus(widget.itemId, _status);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = ref
        .watch(itemsNotifierProvider)
        .where((i) => i.id == widget.itemId)
        .firstOrNull;
    if (item == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(l10n.itemNotFound),
      );
    }
    _ensureFrom(item);
    final suggestions = ref.read(itemsRepositoryProvider).allTags();
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.editItem,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              decoration: InputDecoration(
                labelText: l10n.title,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: InputDecoration(
                labelText: l10n.type,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final c in ItemCategory.values)
                  DropdownMenuItem(value: c.storageKey, child: Text(c.label)),
              ],
              onChanged: (v) {
                if (v == null) return;
                setState(() => _type = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _unit,
              decoration: InputDecoration(
                labelText: l10n.unitLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: InputDecoration(
                labelText: l10n.status,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: 'in_progress',
                  child: Text(l10n.statusInProgress),
                ),
                DropdownMenuItem(
                  value: 'paused',
                  child: Text(l10n.statusPaused),
                ),
                DropdownMenuItem(
                  value: 'dropped',
                  child: Text(l10n.statusDropped),
                ),
                DropdownMenuItem(
                  value: 'completed',
                  child: Text(l10n.statusCompleted),
                ),
              ],
              onChanged: (v) {
                if (v == null) return;
                setState(() => _status = v);
              },
            ),
            const SizedBox(height: 8),
            Text(
              l10n.pinLevel,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            SegmentedButton<PinTier>(
              segments: [
                ButtonSegment(value: PinTier.none, label: Text(l10n.pinNone)),
                ButtonSegment(
                  value: PinTier.watching,
                  label: Text(l10n.pinWatching),
                ),
                ButtonSegment(
                  value: PinTier.priority,
                  label: Text(l10n.pinPriority),
                ),
              ],
              selected: {item.pinTier},
              onSelectionChanged: (s) async {
                await ref
                    .read(itemsNotifierProvider.notifier)
                    .setPinTier(item.id, s.first);
              },
            ),
            const SizedBox(height: 12),
            Text(
              _userScore != null
                  ? l10n.myScoreWithValue(formatUserScore(_userScore!))
                  : l10n.myScoreUnrated,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            Slider(
              value: _userScore ?? 7.0,
              min: 0,
              max: 10,
              divisions: 100,
              activeColor: AppColors.lightNovel,
              onChanged: (v) => setState(() => _userScore = roundUserScore(v)),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _userScore = null),
                child: Text(l10n.clearScore),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.tags,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            TagsEditor(
              tags: _tags,
              suggestions: suggestions,
              onChanged: (t) => setState(() => _tags = t),
            ),
            if (item.score != null) ...[
              const SizedBox(height: 12),
              Text(
                l10n.siteScoreReadonly(item.score!.toStringAsFixed(1)),
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                const Spacer(),
                FilledButton(onPressed: _save, child: Text(l10n.save)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
