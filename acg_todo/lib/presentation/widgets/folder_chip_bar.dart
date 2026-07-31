import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:acg_todo/core/l10n/locale_settings.dart';
import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/domain/entities/folder.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/domain/entities/system_folders.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/folders_provider.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/widgets/paper_filter_chip.dart';

class FolderChipBar extends ConsumerWidget {
  /// null = all, [kFolderFilterUncategorized] = uncategorized, else folder id
  final String? selectedFolderFilter;
  final ValueChanged<String?> onSelected;
  final String? dropHighlightFolderId;
  final Future<void> Function(Item item, String? folderId)? onItemDropped;
  final ValueChanged<String?>? onDragEnterFolder;
  final VoidCallback? onDragLeaveFolder;

  const FolderChipBar({
    super.key,
    required this.selectedFolderFilter,
    required this.onSelected,
    this.dropHighlightFolderId,
    this.onItemDropped,
    this.onDragEnterFolder,
    this.onDragLeaveFolder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final folders = ref.watch(foldersNotifierProvider);
    final items = ref.watch(itemsNotifierProvider);

    int countIn(String? folderId) {
      if (folderId == null) return items.length;
      if (folderId == kFolderFilterUncategorized) {
        return items.where((i) => i.folderId == null).length;
      }
      return items.where((i) => i.folderId == folderId).length;
    }

    Widget dropWrap({required String? folderId, required Widget child}) {
      if (onItemDropped == null) return child;
      return DragTarget<Item>(
        onWillAcceptWithDetails: (d) {
          onDragEnterFolder?.call(folderId);
          if (folderId == kFolderFilterUncategorized) {
            return d.data.folderId != null;
          }
          if (folderId == null) return false;
          return d.data.folderId != folderId;
        },
        onLeave: (_) => onDragLeaveFolder?.call(),
        onAcceptWithDetails: (d) {
          onDragLeaveFolder?.call();
          final target = folderId == kFolderFilterUncategorized
              ? null
              : folderId;
          onItemDropped!(d.data, target);
        },
        builder: (context, candidate, rejected) {
          final hot = candidate.isNotEmpty || dropHighlightFolderId == folderId;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            decoration: hot
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.45),
                        blurRadius: 8,
                      ),
                    ],
                  )
                : null,
            child: child,
          );
        },
      );
    }

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _FolderChip(
            label: l10n.all,
            count: countIn(null),
            selected: selectedFolderFilter == null,
            color: AppColors.textPrimary,
            onTap: () => onSelected(null),
          ),
          const SizedBox(width: 8),
          dropWrap(
            folderId: kFolderFilterUncategorized,
            child: _FolderChip(
              label: l10n.uncategorized,
              count: countIn(kFolderFilterUncategorized),
              selected: selectedFolderFilter == kFolderFilterUncategorized,
              color: AppColors.textSecondary,
              onTap: () => onSelected(kFolderFilterUncategorized),
            ),
          ),
          for (final folder in folders) ...[
            const SizedBox(width: 8),
            dropWrap(
              folderId: folder.id,
              child: _FolderChip(
                label: displayFolderName(l10n, folder),
                count: countIn(folder.id),
                selected: selectedFolderFilter == folder.id,
                color: folder.colorValue != null
                    ? Color(folder.colorValue!)
                    : AppColors.manga,
                onTap: () => onSelected(folder.id),
                onLongPress: () => _showFolderActions(context, ref, folder),
              ),
            ),
          ],
          const SizedBox(width: 8),
          _AddFolderChip(onTap: () => _showCreateDialog(context, ref)),
        ],
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final name = await showFolderNameDialog(context, title: l10n.newFolder);
    if (name == null || name.isEmpty) return;
    await ref.read(foldersNotifierProvider.notifier).create(name);
  }

  Future<void> _showFolderActions(
    BuildContext context,
    WidgetRef ref,
    Folder folder,
  ) async {
    final l10n = AppLocalizations.of(context);
    if (folder.id == SystemFolders.completedId) {
      // No dedicated l10n key yet (also used on collection page).
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.systemFolderLocked),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.paperElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final sheet = AppLocalizations.of(ctx);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(sheet.rename),
                onTap: () => Navigator.pop(ctx, 'rename'),
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: AppColors.danger),
                title: Text(sheet.deleteFolder),
                subtitle: Text(sheet.deleteFolderItemsUncategorized),
                onTap: () => Navigator.pop(ctx, 'delete'),
              ),
            ],
          ),
        );
      },
    );
    if (!context.mounted || action == null) return;

    if (action == 'rename') {
      final name = await showFolderNameDialog(
        context,
        title: l10n.rename,
        initial: folder.name,
      );
      if (name != null && name.isNotEmpty) {
        await ref
            .read(foldersNotifierProvider.notifier)
            .rename(folder.id, name);
      }
    } else if (action == 'delete') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          final dlg = AppLocalizations.of(ctx);
          return AlertDialog(
            title: Text(dlg.deleteFolderTitle),
            content: Text(dlg.deleteFolderBody(folder.name)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(dlg.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  dlg.delete,
                  style: TextStyle(color: AppColors.danger),
                ),
              ),
            ],
          );
        },
      );
      if (ok == true) {
        await ref.read(foldersNotifierProvider.notifier).delete(folder.id);
        if (selectedFolderFilter == folder.id) {
          onSelected(null);
        }
      }
    }
  }
}

Future<String?> showFolderNameDialog(
  BuildContext context, {
  required String title,
  String? initial,
}) {
  final controller = TextEditingController(text: initial ?? '');
  return showDialog<String>(
    context: context,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          decoration: InputDecoration(
            hintText: l10n.folderNameHint,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      );
    },
  );
}

class _FolderChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _FolderChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.color,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return PaperFilterChip(
      label: label,
      selected: selected,
      accent: color,
      onTap: onTap,
      onLongPress: onLongPress,
      icon: Icons.folder_outlined,
      countLabel: '$count',
    );
  }
}

class _AddFolderChip extends StatelessWidget {
  final VoidCallback onTap;

  const _AddFolderChip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PaperFilterChip(
      label: l10n.newFolderShort,
      selected: false,
      accent: AppColors.inkMuted,
      onTap: onTap,
      icon: Icons.add,
    );
  }
}
