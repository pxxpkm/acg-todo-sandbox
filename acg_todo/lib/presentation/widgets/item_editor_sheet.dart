import 'package:flutter/foundation.dart' show listEquals;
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
    builder: (ctx) => ItemEditorBody(itemId: item.id),
  );
}

class ItemEditorBody extends ConsumerStatefulWidget {
  final String itemId;
  final VoidCallback? onDetails;
  const ItemEditorBody({super.key, required this.itemId, this.onDetails});

  @override
  ConsumerState<ItemEditorBody> createState() => _ItemEditorBodyState();
}

class _ItemEditorBodyState extends ConsumerState<ItemEditorBody> {
  late TextEditingController _title;
  late TextEditingController _unit;
  late String _type;
  late String _status;
  late List<String> _tags;
  double? _userScore;
  late int _progress;
  late PinTier _pin;
  bool _confirming = false;
  bool _saving = false;
  String? _error;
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
    _progress = item.currentUnits;
    _pin = item.pinTier;
    _type = item.type;
    _status = item.status;
    _tags = List<String>.from(item.tags);
    _userScore = item.userScore;
    _inited = true;
  }

  Future<void> _save(Item item) async {
    if (_saving) return;
    final l = AppLocalizations.of(context);
    if (_title.text.trim().isEmpty) {
      setState(() => _error = l.titleRequired);
      return;
    }
    final title = _title.text, unit = _unit.text;
    final notifier = ref.read(itemsNotifierProvider.notifier);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (title != item.title && !await notifier.updateTitle(item.id, title)) {
        if (mounted) setState(() => _error = l.titleRequired);
        return;
      }
      if (_type != item.type) await notifier.updateType(item.id, _type);
      if (unit != item.unitLabel) await notifier.updateUnitLabel(item.id, unit);
      if (!listEquals(item.tags, _tags)) await notifier.setTags(item.id, _tags);
      if (_userScore != item.userScore) {
        await notifier.setUserScore(item.id, _userScore);
      }
      if (_pin != item.pinTier) await notifier.setPinTier(item.id, _pin);
      if (_progress != item.currentUnits) {
        await notifier.updateProgress(item.id, _progress);
      }
      // Reaching the final unit can already have completed the work.
      final updated = ref.read(itemsRepositoryProvider).getById(item.id);
      if (updated != null && _status != updated.status) {
        await notifier.setStatus(item.id, _status);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
    final embedded = widget.onDetails != null;
    final bottom = embedded ? 0.0 : MediaQuery.viewInsetsOf(context).bottom;
    final total = item.totalUnits;
    void step(int delta) {
      setState(() {
        _progress += delta;
        if (total != null && total > 0 && _progress >= total) {
          _status = 'completed';
        } else if (delta < 0 && _status == 'completed') {
          _status = 'in_progress';
        }
      });
    }

    final changed =
        _progress != item.currentUnits ||
        _title.text != item.title ||
        _unit.text != item.unitLabel ||
        _type != item.type ||
        _pin != item.pinTier ||
        _status != item.status ||
        _userScore != item.userScore ||
        !listEquals(_tags, item.tags);
    final fields = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            maxLines: embedded ? 2 : 1,
            minLines: 1,
            onChanged: (_) => setState(() => _error = null),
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
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.unitLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          if (embedded) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 18,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '$_progress / ${total ?? "?"} ${item.unitLabel}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  onPressed: _progress > 0 ? () => step(-1) : null,
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  onPressed: total == null || _progress < total
                      ? () => step(1)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            if (total != null && total > 0)
              LinearProgressIndicator(
                value: (_progress / total).clamp(0, 1),
                minHeight: 3,
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(4),
              ),
          ],
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            key: ValueKey(_status),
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
              DropdownMenuItem(value: 'paused', child: Text(l10n.statusPaused)),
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
            selected: {_pin},
            onSelectionChanged: (s) => setState(() => _pin = s.first),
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
        ],
      ),
    );
    return PopScope(
      canPop: !_saving && !changed,
      onPopInvokedWithResult: (popped, result) async {
        if (popped || _saving || !changed || _confirming) return;
        _confirming = true;
        final zh = Localizations.localeOf(context).languageCode == 'zh';
        final discard = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(zh ? '放棄未儲存的修改？' : 'Discard unsaved changes?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(zh ? '繼續編輯' : 'Keep editing'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(zh ? '放棄修改' : 'Discard'),
              ),
            ],
          ),
        );
        _confirming = false;
        if (context.mounted && discard == true) Navigator.pop(context, result);
      },
      child: AbsorbPointer(
        absorbing: _saving,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.editItem,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (embedded)
                      TextButton.icon(
                        onPressed: widget.onDetails,
                        icon: const Icon(Icons.info_outline, size: 18),
                        label: Text(l10n.details),
                      ),
                  ],
                ),
              ),
              Flexible(
                fit: embedded ? FlexFit.tight : FlexFit.loose,
                child: fields,
              ),
              if (_error != null)
                Text(
                  _error!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.maybePop(context),
                      child: Text(l10n.cancel),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () => _save(item),
                      icon: Icon(
                        _saving ? Icons.hourglass_empty : Icons.check,
                        size: 18,
                      ),
                      label: Text(l10n.save),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
