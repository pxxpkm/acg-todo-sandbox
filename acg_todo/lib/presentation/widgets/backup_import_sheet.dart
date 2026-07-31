import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_typography.dart';
import 'package:acg_todo/core/utils/web_file_io.dart';
import 'package:acg_todo/data/repositories/library_backup_repository.dart';
import 'package:acg_todo/domain/services/library_backup_service.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/daily_goal_provider.dart';
import 'package:acg_todo/presentation/providers/folders_provider.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';

Future<void> showBackupImportSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.paperElevated,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const BackupImportSheet(),
  );
}

class BackupImportSheet extends ConsumerStatefulWidget {
  const BackupImportSheet({super.key});

  @override
  ConsumerState<BackupImportSheet> createState() => _BackupImportSheetState();
}

class _BackupImportSheetState extends ConsumerState<BackupImportSheet> {
  final _pasteController = TextEditingController();
  BackupImportMode _mode = BackupImportMode.merge;
  bool _importSettings = true;
  bool _busy = false;
  String? _error;
  MergePlan? _preview;
  String? _jsonSource;

  @override
  void dispose() {
    _pasteController.dispose();
    super.dispose();
  }

  LibraryBackupRepository get _repo =>
      ref.read(libraryBackupRepositoryProvider);

  void _previewFrom(String json) {
    try {
      final plan = _repo.previewImport(
        json,
        mode: _mode,
        importSettings: _importSettings,
      );
      setState(() {
        _jsonSource = json;
        _preview = plan;
        _error = null;
      });
    } on BackupParseException catch (e) {
      setState(() {
        _jsonSource = null;
        _preview = null;
        _error = e.message;
      });
    } catch (e) {
      setState(() {
        _jsonSource = null;
        _preview = null;
        _error = AppLocalizations.of(context).errorReadBackup('$e');
      });
    }
  }

  Future<void> _pickFile() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final text = await pickTextFile();
      if (text == null || text.trim().isEmpty) {
        setState(() => _busy = false);
        return;
      }
      _pasteController.text = text;
      _previewFrom(text);
    } catch (e) {
      setState(() =>
          _error = AppLocalizations.of(context).errorPickFile('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _fromPaste() {
    final t = _pasteController.text.trim();
    if (t.isEmpty) {
      setState(
        () => _error = AppLocalizations.of(context).errorPasteEmpty,
      );
      return;
    }
    _previewFrom(t);
  }

  Future<void> _confirmImport() async {
    final json = _jsonSource;
    if (json == null) return;
    final l10n = AppLocalizations.of(context);

    if (_mode == BackupImportMode.replace) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          final dlg = AppLocalizations.of(ctx);
          return AlertDialog(
            title: Text(dlg.replaceLocalTitle),
            content: Text(dlg.replaceLocalBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(dlg.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: Text(dlg.confirmReplace),
              ),
            ],
          );
        },
      );
      if (ok != true) return;
    }

    setState(() => _busy = true);
    try {
      final result = await _repo.importJson(
        json,
        mode: _mode,
        importSettings: _importSettings,
      );
      ref.invalidate(itemsNotifierProvider);
      ref.invalidate(foldersNotifierProvider);
      ref.invalidate(multiGoalProvider);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _mode == BackupImportMode.replace
                ? l10n.restoredN(result.itemsAdded)
                : l10n.mergedN(result.itemsAdded, result.itemsMerged),
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _busy = false;
        _error = AppLocalizations.of(context).errorImportGeneric('$e');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.importBackupTitle, style: AppTypography.title),
            const SizedBox(height: 8),
            Text(
              l10n.importBackupDesc,
              style: AppTypography.caption,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _pickFile,
                    icon: const Icon(Icons.upload_file, size: 18),
                    label: Text(l10n.pickJsonFile),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _fromPaste,
                    icon: const Icon(Icons.content_paste, size: 18),
                    label: Text(l10n.parsePasted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pasteController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: l10n.pasteJsonHint,
                alignLabelWithHint: true,
              ),
              style: AppTypography.micro.copyWith(
                fontFamily: 'monospace',
                color: AppColors.inkPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.mode, style: AppTypography.caption),
            const SizedBox(height: 4),
            SegmentedButton<BackupImportMode>(
              segments: [
                ButtonSegment(
                  value: BackupImportMode.merge,
                  label: Text(l10n.merge),
                  icon: const Icon(Icons.merge_type, size: 16),
                ),
                ButtonSegment(
                  value: BackupImportMode.replace,
                  label: Text(l10n.replace),
                  icon: const Icon(Icons.warning_amber, size: 16),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: _busy
                  ? null
                  : (s) {
                      setState(() => _mode = s.first);
                      if (_jsonSource != null) _previewFrom(_jsonSource!);
                    },
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: _importSettings,
              onChanged: _busy
                  ? null
                  : (v) {
                      setState(() => _importSettings = v ?? true);
                      if (_jsonSource != null) _previewFrom(_jsonSource!);
                    },
              title: Text(
                _mode == BackupImportMode.merge
                    ? l10n.mergeProgressKeepGoals
                    : l10n.restoreGoalsAndProgress,
                style: AppTypography.caption.copyWith(
                  color: AppColors.inkPrimary,
                ),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: AppTypography.caption.copyWith(color: AppColors.danger),
              ),
            ],
            if (_preview != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.paperSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Text(
                  _mode == BackupImportMode.replace
                      ? l10n.previewWriteN(_preview!.itemsToWrite.length)
                      : l10n.previewMergeDetail(
                          _preview!.itemsAdded,
                          _preview!.itemsMerged,
                          _preview!.itemsUnchanged,
                          _preview!.foldersAdded,
                        ),
                  style: AppTypography.body.copyWith(fontSize: 13),
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy || _preview == null ? null : _confirmImport,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.confirmImport),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Export helpers used from settings.
Future<void> exportLibraryBackup(WidgetRef ref, BuildContext context) async {
  final repo = ref.read(libraryBackupRepositoryProvider);
  final json = repo.exportJsonString();
  final stamp = DateTime.now()
      .toIso8601String()
      .replaceAll(':', '-')
      .split('.')
      .first;
  final name = 'acg-todo-backup-$stamp.json';
  final l10n = AppLocalizations.of(context);
  try {
    await downloadTextFile(name, json);
    await ref.read(goalSettingsStoreProvider).markBackupExported();
    ref.read(dailyGoalTickProvider.notifier).state++;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.downloadedName(name))),
      );
    }
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: json));
    await ref.read(goalSettingsStoreProvider).markBackupExported();
    ref.read(dailyGoalTickProvider.notifier).state++;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.downloadFailedCopied),
        ),
      );
    }
  }
}
