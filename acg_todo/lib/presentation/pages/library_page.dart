import 'package:flutter/material.dart';
import 'package:acg_todo/presentation/widgets/cover_gallery.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:reorderable_grid_view/reorderable_grid_view.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_scaffold.dart';
import 'package:acg_todo/core/theme/app_shadows.dart';
import 'package:acg_todo/core/theme/app_typography.dart';
import 'package:acg_todo/presentation/widgets/paper_filter_chip.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/domain/entities/item_category.dart';
import 'package:acg_todo/domain/entities/pin_tier.dart';
import 'package:acg_todo/domain/services/item_sort_service.dart';
import 'package:acg_todo/core/l10n/locale_settings.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/home/home_item_query.dart';
import 'package:acg_todo/presentation/home/home_layout.dart';
import 'package:acg_todo/presentation/providers/daily_goal_provider.dart';
import 'package:acg_todo/presentation/providers/folders_provider.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';
import 'package:acg_todo/presentation/widgets/category_chip.dart';
import 'package:acg_todo/presentation/widgets/deadline_editor_sheet.dart';
import 'package:acg_todo/presentation/widgets/edit_total_units_dialog.dart';
import 'package:acg_todo/presentation/widgets/folder_chip_bar.dart';
import 'package:acg_todo/presentation/widgets/folder_tile.dart';
import 'package:acg_todo/presentation/widgets/bookshelf/library_bookshelf.dart';
import 'package:acg_todo/presentation/widgets/bookshelf/shelf_math.dart';
import 'package:acg_todo/presentation/widgets/item_editor_sheet.dart';
import 'package:acg_todo/presentation/widgets/motion/fade_slide_in.dart';
import 'package:acg_todo/presentation/widgets/move_to_folder_sheet.dart';
import 'package:acg_todo/presentation/utils/increment_with_juice.dart';
import 'package:acg_todo/presentation/widgets/poster_card.dart';
import 'package:acg_todo/presentation/widgets/poster_gacha_dialog.dart';
import 'package:acg_todo/presentation/widgets/user_score_editor.dart';

/// Full poster wall: filters, sort, multi-select, FAB.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  ItemCategory? _typeFilter;
  String? _folderFilter;

  /// Last route `folder` query we applied (avoids fighting chip ↔ URL).
  String? _lastRouteFolderQuery;

  /// null = all tags; '' = no tags; else tag name
  String? _tagFilter;
  String? _dropHighlightFolderId;
  bool _selectionMode = false;
  final Set<String> _selectedIds = {};
  bool _searchOpen = false;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _pageFocus = FocusNode(debugLabel: 'library_page');

  /// Keyboard hotkey focus index into the current filtered list (−1 = none).
  int _focusIndex = -1;

  HomeSortMode get _sortMode =>
      ref.read(goalSettingsStoreProvider).homeSortMode;

  BoxFit get _posterFit {
    final fit = ref.read(goalSettingsStoreProvider).posterImageFit;
    return fit == 'contain' ? BoxFit.contain : BoxFit.cover;
  }

  String get _searchQuery => _searchController.text;

  bool get _hasSearch => _searchQuery.trim().isNotEmpty;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncFolderFromRoute();
  }

  void _syncFolderFromRoute() {
    final raw = GoRouterState.of(context).uri.queryParameters['folder'];
    if (raw == _lastRouteFolderQuery) return;
    _lastRouteFolderQuery = raw;
    final parsed = parseLibraryFolderQuery(raw);
    if (parsed != _folderFilter) {
      setState(() => _folderFilter = parsed);
    }
  }

  void _setFolderFilter(String? value) {
    setState(() => _folderFilter = value);
    final param = libraryFolderQueryParam(value);
    _lastRouteFolderQuery = param;
    if (!mounted) return;
    context.go(libraryLocationForFolder(value));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _pageFocus.dispose();
    super.dispose();
  }

  List<Item> _filterItems(
    List<Item> items,
    HomeSortMode sortMode, {
    bool sortAscending = false,
  }) {
    return filterAndSortHomeItems(
      items: items,
      sortMode: sortMode,
      sortAscending: sortAscending,
      typeKey: _typeFilter?.storageKey,
      folderFilter: _folderFilter,
      tagFilter: _tagFilter,
      searchQuery: _searchQuery,
    );
  }

  void _openSearch() {
    setState(() => _searchOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  void _closeSearch() {
    setState(() {
      _searchOpen = false;
      _searchController.clear();
    });
    _pageFocus.requestFocus();
  }

  void _selectAllFiltered(List<Item> items) {
    if (!_selectionMode || items.isEmpty) return;
    setState(() {
      _selectedIds
        ..clear()
        ..addAll(items.map((e) => e.id));
    });
  }

  void _onSlashShortcut() {
    if (_selectionMode) return;
    // Don't steal keys while the search field (or any text field) is focused.
    if (_searchFocus.hasFocus) return;
    final primary = FocusManager.instance.primaryFocus;
    if (primary?.context?.findAncestorStateOfType<EditableTextState>() !=
        null) {
      return;
    }
    _openSearch();
  }

  void _onEscapeShortcut() {
    if (_searchOpen || _hasSearch) {
      _closeSearch();
      return;
    }
    if (_selectionMode) {
      _exitSelection();
    }
  }

  void _toggleSelect(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _exitSelection() {
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    final n = _selectedIds.length;
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final dlg = AppLocalizations.of(ctx);
        return AlertDialog(
          title: Text(dlg.batchDeleteTitle),
          content: Text(dlg.batchDeleteBody(n)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(dlg.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(dlg.delete, style: TextStyle(color: AppColors.danger)),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    await ref
        .read(itemsNotifierProvider.notifier)
        .deleteItems(_selectedIds.toList());
    if (!mounted) return;
    _exitSelection();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.deletedNItems(n)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmDeleteOne(Item item) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final dlg = AppLocalizations.of(ctx);
        return AlertDialog(
          title: Text(dlg.deleteItemTitle),
          content: Text(dlg.deleteItemBody(item.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(dlg.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(dlg.delete, style: TextStyle(color: AppColors.danger)),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    await ref.read(itemsNotifierProvider.notifier).deleteItem(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.deleted), behavior: SnackBarBehavior.floating),
    );
  }

  /// Reorder only in manual sort + folder/uncategorized + no search.
  bool get _itemListReorder =>
      _sortMode == HomeSortMode.manual && _folderFilter != null && !_hasSearch;

  /// Mixed folder tiles: only "全部" + 手動 + 無搜尋.
  bool _useMixedHome(HomeSortMode sortMode) => useMixedHomeLayout(
    folderFilter: _folderFilter,
    sortMode: sortMode,
    searchQuery: _searchQuery,
  );

  Future<void> _onReorder(
    int oldIndex,
    int newIndex,
    List<Item> filtered,
  ) async {
    // ReorderableGridView already applies Flutter-style newIndex; keep prior math.
    if (oldIndex == newIndex) return;
    final list = List<Item>.from(filtered);
    if (oldIndex >= list.length) return;
    final item = list.removeAt(oldIndex);
    final insertAt = newIndex.clamp(0, list.length);
    list.insert(insertAt, item);
    await ref.read(itemsNotifierProvider.notifier).reorderVisibleItems(list);
  }

  /// Shelf long-press-drag: drop onto another book slot.
  /// Switches sort to manual so the new order sticks after refresh.
  Future<void> _onShelfReorder(
    int oldIndex,
    int newIndex,
    List<Item> filtered,
  ) async {
    if (oldIndex == newIndex) return;
    if (oldIndex < 0 || oldIndex >= filtered.length) return;
    if (newIndex < 0 || newIndex >= filtered.length) return;
    final store = ref.read(goalSettingsStoreProvider);
    if (store.homeSortMode != HomeSortMode.manual) {
      await store.setHomeSortMode(HomeSortMode.manual);
      ref.read(dailyGoalTickProvider.notifier).state++;
    }
    final reordered = shelfReorderList(filtered, oldIndex, newIndex);
    final before = filtered.map((e) => e.id).join(',');
    final after = reordered.map((e) => e.id).join(',');
    if (before == after) return;
    await ref
        .read(itemsNotifierProvider.notifier)
        .reorderVisibleItems(reordered);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.shelfOrderUpdated),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _setPinTier(Item item, PinTier tier) async {
    await ref.read(itemsNotifierProvider.notifier).setPinTier(item.id, tier);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final msg = switch (tier) {
      PinTier.watching => l10n.pinnedToWatching,
      PinTier.priority => l10n.pinnedToPriority,
      PinTier.none => l10n.unpinned,
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _onIncrement(Item item) =>
      incrementWithJuice(context, ref, item);

  bool get _hotkeysEnabled =>
      !_selectionMode && !_searchOpen && !_searchFocus.hasFocus;

  void _moveFocus(int delta, List<Item> filtered) {
    if (!_hotkeysEnabled || filtered.isEmpty) return;
    setState(() {
      if (_focusIndex < 0) {
        _focusIndex = delta >= 0 ? 0 : filtered.length - 1;
      } else {
        _focusIndex = (_focusIndex + delta).clamp(0, filtered.length - 1);
      }
    });
  }

  void _openFocused(List<Item> filtered) {
    if (!_hotkeysEnabled || _focusIndex < 0 || _focusIndex >= filtered.length) {
      return;
    }
    context.push('/item/${filtered[_focusIndex].id}');
  }

  Future<void> _incrementFocused(List<Item> filtered) async {
    if (!_hotkeysEnabled || _focusIndex < 0 || _focusIndex >= filtered.length) {
      return;
    }
    await _onIncrement(filtered[_focusIndex]);
  }

  void _openGacha(List<Item> allItems) {
    if (!_hotkeysEnabled || allItems.isEmpty) return;
    showPosterGachaDialog(
      context,
      items: allItems,
      onOpenItem: (item) => context.push('/item/${item.id}'),
    );
  }

  Future<void> _openMoveSheet(Item item) async {
    await showMoveToFolderSheet(
      context,
      ref,
      itemId: item.id,
      currentFolderId: item.folderId,
    );
  }

  Future<void> _openDeadline(Item item) async {
    await showDeadlineEditor(
      context,
      ref,
      itemId: item.id,
      currentDeadline: item.deadline,
      remindMode: item.deadlineRemindMode,
      customOffsets: item.customDeadlineOffsets,
    );
  }

  Future<void> _dropIntoFolder(Item item, String? folderId) async {
    await ref
        .read(itemsNotifierProvider.notifier)
        .moveToFolder(item.id, folderId);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final name = folderId == null
        ? l10n.uncategorized
        : (ref
                  .read(foldersNotifierProvider)
                  .where((f) => f.id == folderId)
                  .firstOrNull
                  ?.name ??
              l10n.folder);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.movedToFolder(name)),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _setAsHomeHero(Item item) async {
    await ref.read(goalSettingsStoreProvider).pinHomeHero(item.id);
    ref.read(dailyGoalTickProvider.notifier).state++;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.setAsHomeHero(item.title)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  void _showItemMenu(Item item) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.paperElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx);
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Quick actions (shelf long-press; wall ⋮ same) ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.inkMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                ListTile(
                  leading:
                      Icon(Icons.add_circle_outline, color: AppColors.accent),
                  title: Text(l10n.plusOne),
                  onTap: () {
                    Navigator.pop(ctx);
                    _onIncrement(item);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.open_in_new),
                  title: Text(l10n.openDetail),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push('/item/${item.id}');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: Text(l10n.setHomeHeroMenu),
                  subtitle: Text(l10n.setHomeHeroMenuHint),
                  onTap: () {
                    Navigator.pop(ctx);
                    _setAsHomeHero(item);
                  },
                ),
                const Divider(height: 8),
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(l10n.moveToFolder),
                  onTap: () {
                    Navigator.pop(ctx);
                    _openMoveSheet(item);
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.local_fire_department,
                    color: item.pinTier == PinTier.watching
                        ? AppColors.anime
                        : null,
                  ),
                  title: Text(
                    item.pinTier == PinTier.watching
                        ? l10n.checkedPinWatching
                        : l10n.pinToWatching,
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _setPinTier(
                      item,
                      item.pinTier == PinTier.watching
                          ? PinTier.none
                          : PinTier.watching,
                    );
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.star,
                    color: item.pinTier == PinTier.priority
                        ? AppColors.lightNovel
                        : null,
                  ),
                  title: Text(
                    item.pinTier == PinTier.priority
                        ? l10n.checkedPinPriority
                        : l10n.pinToPriority,
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _setPinTier(
                      item,
                      item.pinTier == PinTier.priority
                          ? PinTier.none
                          : PinTier.priority,
                    );
                  },
                ),
                if (item.isPinned)
                  ListTile(
                    leading: const Icon(Icons.push_pin_outlined),
                    title: Text(l10n.removePin),
                    onTap: () {
                      Navigator.pop(ctx);
                      _setPinTier(item, PinTier.none);
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.numbers),
                  title: Text(l10n.editTotal),
                  onTap: () {
                    Navigator.pop(ctx);
                    showEditTotalUnitsDialog(context, ref, item: item);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.star_half),
                  title: Text(l10n.myScore),
                  onTap: () {
                    Navigator.pop(ctx);
                    showUserScoreEditor(context, ref, item: item);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l10n.editItem),
                  onTap: () {
                    Navigator.pop(ctx);
                    showItemEditorSheet(context, ref, item: item);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: Text(l10n.deadlineAndReminders),
                  onTap: () {
                    Navigator.pop(ctx);
                    _openDeadline(item);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: Text(l10n.editRemark),
                  onTap: () {
                    Navigator.pop(ctx);
                    _editRemark(item);
                  },
                ),
                if (item.status == 'completed')
                  ListTile(
                    leading: const Icon(Icons.undo),
                    title: Text(l10n.uncomplete),
                    onTap: () async {
                      Navigator.pop(ctx);
                      await ref
                          .read(itemsNotifierProvider.notifier)
                          .uncomplete(item.id);
                    },
                  ),
                ListTile(
                  leading: Icon(Icons.delete_outline, color: AppColors.danger),
                  title: Text(
                    l10n.delete,
                    style: TextStyle(color: AppColors.danger),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDeleteOne(item);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editRemark(Item item) async {
    final controller = TextEditingController(text: item.remark ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx);
        return AlertDialog(
          title: Text(l10n.sectionNotes),
          content: TextField(
            controller: controller,
            maxLines: 5,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.notesHint,
              border: const OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
    if (result == null) return;
    await ref
        .read(itemsNotifierProvider.notifier)
        .updateRemark(item.id, result);
  }

  Future<void> _setSortMode(HomeSortMode mode) async {
    await ref.read(goalSettingsStoreProvider).setHomeSortMode(mode);
    setState(() {});
  }

  Future<void> _setSortAscending(bool ascending) async {
    await ref.read(goalSettingsStoreProvider).setHomeSortAscending(ascending);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(itemsNotifierProvider);
    final folders = ref.watch(foldersNotifierProvider);
    ref.watch(dailyGoalTickProvider);
    final store = ref.watch(goalSettingsStoreProvider);
    final density = store.homeGridDensity;
    final sortMode = store.homeSortMode;
    final sortAscending = store.homeSortAscending;
    final layout = homeGridLayout(density);
    final filtered = _filterItems(
      items,
      sortMode,
      sortAscending: sortAscending,
    );
    // Library shows all filtered items (pins included; board lives on dashboard).
    final gridItems = filtered;
    final allTags = ref.read(itemsRepositoryProvider).allTags();
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    final densityLabels = {
      'auto': zh ? '自動排滿' : 'Auto fit',
      'large': zh ? '寬鬆' : 'Spacious',
      'comfortable': zh ? '標準' : 'Standard',
      'compact': zh ? '緊湊' : 'Compact',
    };

    final safeFocus = _focusIndex >= gridItems.length
        ? (gridItems.isEmpty ? -1 : gridItems.length - 1)
        : _focusIndex;
    if (safeFocus != _focusIndex) {
      // Defer mutation out of build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _focusIndex = safeFocus);
      });
    }
    final focusedId = (safeFocus >= 0 && safeFocus < gridItems.length)
        ? gridItems[safeFocus].id
        : null;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.slash): _onSlashShortcut,
        const SingleActivator(LogicalKeyboardKey.escape): _onEscapeShortcut,
        const SingleActivator(LogicalKeyboardKey.keyA, control: true): () =>
            _selectAllFiltered(filtered),
        const SingleActivator(LogicalKeyboardKey.keyA, meta: true): () =>
            _selectAllFiltered(filtered),
        // Game-style hotkeys (disabled during search / multi-select).
        const SingleActivator(LogicalKeyboardKey.keyJ): () =>
            _moveFocus(1, gridItems),
        const SingleActivator(LogicalKeyboardKey.keyK): () =>
            _moveFocus(-1, gridItems),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _moveFocus(1, gridItems),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _moveFocus(-1, gridItems),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _moveFocus(1, gridItems),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _moveFocus(-1, gridItems),
        const SingleActivator(LogicalKeyboardKey.enter): () =>
            _openFocused(gridItems),
        const SingleActivator(LogicalKeyboardKey.keyO): () =>
            _openFocused(gridItems),
        const SingleActivator(LogicalKeyboardKey.equal): () =>
            _incrementFocused(gridItems),
        const SingleActivator(LogicalKeyboardKey.equal, shift: true): () =>
            _incrementFocused(gridItems),
        const SingleActivator(LogicalKeyboardKey.numpadAdd): () =>
            _incrementFocused(gridItems),
        const SingleActivator(LogicalKeyboardKey.add): () =>
            _incrementFocused(gridItems),
        const SingleActivator(LogicalKeyboardKey.keyG): () =>
            _openGacha(items),
        // m = menu for focused shelf/wall item
        const SingleActivator(LogicalKeyboardKey.keyM): () {
          if (!_hotkeysEnabled ||
              safeFocus < 0 ||
              safeFocus >= gridItems.length) {
            return;
          }
          _showItemMenu(gridItems[safeFocus]);
        },
      },
      child: Focus(
        focusNode: _pageFocus,
        autofocus: true,
        child: AppScaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 8, 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selectionMode
                              ? l10n.selectedCount(_selectedIds.length)
                              : l10n.library,
                          style: AppTypography.display.copyWith(
                            fontSize: _selectionMode ? 20 : 24,
                          ),
                        ),
                      ),
                      if (_selectionMode) ...[
                        TextButton(
                          onPressed: _exitSelection,
                          child: Text(l10n.cancel),
                        ),
                        TextButton(
                          onPressed: _selectedIds.isEmpty
                              ? null
                              : _deleteSelected,
                          child: Text(
                            l10n.delete,
                            style: TextStyle(
                              color: _selectedIds.isEmpty
                                  ? AppColors.inkMuted
                                  : AppColors.danger,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ] else ...[
                        _HeaderIcon(
                          icon: _searchOpen || _hasSearch
                              ? Icons.search_off
                              : Icons.search,
                          onTap: () {
                            if (_searchOpen || _hasSearch) {
                              _closeSearch();
                            } else {
                              _openSearch();
                            }
                          },
                        ),
                        _HeaderIcon(
                          icon: store.libraryViewMode == 'shelf'
                              ? Icons.grid_view_outlined
                              : Icons.collections_bookmark_outlined,
                          tooltip: store.libraryViewMode == 'shelf'
                              ? l10n.switchToWall
                              : l10n.switchToBookshelf,
                          onTap: () async {
                            final next = store.libraryViewMode == 'shelf'
                                ? 'wall'
                                : 'shelf';
                            await store.setLibraryViewMode(next);
                            if (!mounted) return;
                            ref.read(dailyGoalTickProvider.notifier).state++;
                            setState(() {});
                          },
                        ),
                        if (store.libraryViewMode == 'shelf')
                          _HeaderIcon(
                            icon: store.libraryShelfStyle == 'spine'
                                ? Icons.view_week_outlined
                                : Icons.menu_book_outlined,
                            tooltip: store.libraryShelfStyle == 'spine'
                                ? l10n.shelfStyleSpine
                                : l10n.shelfStyleFace,
                            onTap: () async {
                              final next = store.libraryShelfStyle == 'spine'
                                  ? 'face'
                                  : 'spine';
                              await store.setLibraryShelfStyle(next);
                              if (!mounted) return;
                              ref.read(dailyGoalTickProvider.notifier).state++;
                              setState(() {});
                            },
                          ),
                        if (store.libraryViewMode == 'shelf' &&
                            store.libraryShelfStyle == 'spine')
                          PopupMenuButton<String>(
                            tooltip: zh ? '書櫃緊湊度' : 'Shelf density',
                            color: AppColors.paperElevated,
                            position: PopupMenuPosition.under,
                            onSelected: (value) async {
                              await store.setSpineDensity(value);
                              if (mounted) setState(() {});
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem<String>(
                                enabled: false,
                                height: 34,
                                child: Text(zh ? '書櫃緊湊度' : 'Shelf density',
                                    style: TextStyle(fontSize: 12, color: AppColors.inkMuted)),
                              ),
                              for (final entry in densityLabels.entries)
                                CheckedPopupMenuItem<String>(
                                  value: entry.key,
                                  checked: entry.key == store.spineDensity,
                                  child: Text(entry.value),
                                ),
                            ],
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              child: Row(children: [
                                Icon(Icons.tune, size: 20, color: AppColors.inkSecondary),
                                if (MediaQuery.sizeOf(context).width >= 600) ...[
                                  const SizedBox(width: 6),
                                  Text(densityLabels[store.spineDensity]!,
                                      style: TextStyle(color: AppColors.inkSecondary, fontSize: 14)),
                                ],
                              ]),
                            ),
                          ),
                        PopupMenuButton<String>(
                          tooltip: l10n.more,
                          icon: Icon(
                            Icons.more_horiz,
                            color: AppColors.inkSecondary,
                          ),
                          onSelected: (value) {
                            if (value.startsWith('sort:')) {
                              final name = value.substring(5);
                              final mode = HomeSortMode.values.firstWhere(
                                (m) => m.name == name,
                                orElse: () => HomeSortMode.manual,
                              );
                              _setSortMode(mode);
                              return;
                            }
                            switch (value) {
                              case 'dir:asc':
                                _setSortAscending(true);
                              case 'dir:desc':
                                _setSortAscending(false);
                              case 'select':
                                setState(() => _selectionMode = true);
                              case 'stats':
                                context.push('/stats');
                            }
                          },
                          itemBuilder: (ctx) {
                            final modeLabel = sortModeLabel(l10n, sortMode);
                            final dirLabel = sortMode == HomeSortMode.manual
                                ? l10n.sortManual
                                : (sortAscending
                                      ? l10n.sortAscending
                                      : l10n.sortDescending);
                            return [
                              PopupMenuItem(
                                enabled: false,
                                child: Text(
                                  l10n.sortMenuHeader(modeLabel, dirLabel),
                                  style: AppTypography.micro,
                                ),
                              ),
                              for (final m in HomeSortMode.values)
                                PopupMenuItem(
                                  value: 'sort:${m.name}',
                                  child: Text(
                                    m == sortMode
                                        ? '✓ ${sortModeLabel(l10n, m)}'
                                        : sortModeLabel(l10n, m),
                                  ),
                                ),
                              const PopupMenuDivider(),
                              PopupMenuItem(
                                value: 'dir:desc',
                                enabled: sortMode != HomeSortMode.manual,
                                child: Text(
                                  !sortAscending &&
                                          sortMode != HomeSortMode.manual
                                      ? '✓ ${l10n.sortDescending}'
                                      : l10n.sortDescending,
                                ),
                              ),
                              PopupMenuItem(
                                value: 'dir:asc',
                                enabled: sortMode != HomeSortMode.manual,
                                child: Text(
                                  sortAscending &&
                                          sortMode != HomeSortMode.manual
                                      ? '✓ ${l10n.sortAscending}'
                                      : l10n.sortAscending,
                                ),
                              ),
                              const PopupMenuDivider(),
                              PopupMenuItem(
                                value: 'select',
                                child: Text(l10n.select),
                              ),
                              PopupMenuItem(
                                value: 'stats',
                                child: Text(l10n.stats),
                              ),
                            ];
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: NestedScrollView(
                    headerSliverBuilder: (context, innerBoxIsScrolled) {
                      return [
                        if (!_selectionMode && (_searchOpen || _hasSearch))
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocus,
                                onChanged: (_) => setState(() {}),
                                textInputAction: TextInputAction.search,
                                decoration: InputDecoration(
                                  hintText: l10n.searchOnShelfHint,
                                  isDense: true,
                                  filled: true,
                                  fillColor: AppColors.paperElevated,
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 20,
                                  ),
                                  suffixIcon: _hasSearch
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.clear,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {});
                                          },
                                        )
                                      : IconButton(
                                          icon: const Icon(
                                            Icons.close,
                                            size: 18,
                                          ),
                                          onPressed: _closeSearch,
                                        ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 36,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              children: [
                                PaperFilterChip(
                                  label: l10n.all,
                                  selected: _typeFilter == null,
                                  accent: AppColors.inkPrimary,
                                  onTap: () =>
                                      setState(() => _typeFilter = null),
                                ),
                                const SizedBox(width: 6),
                                CategoryChip(
                                  category: ItemCategory.anime,
                                  selected: _typeFilter == ItemCategory.anime,
                                  onTap: () => setState(
                                    () => _typeFilter =
                                        _typeFilter == ItemCategory.anime
                                        ? null
                                        : ItemCategory.anime,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                CategoryChip(
                                  category: ItemCategory.manga,
                                  selected: _typeFilter == ItemCategory.manga,
                                  onTap: () => setState(
                                    () => _typeFilter =
                                        _typeFilter == ItemCategory.manga
                                        ? null
                                        : ItemCategory.manga,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                CategoryChip(
                                  category: ItemCategory.lightNovel,
                                  selected:
                                      _typeFilter == ItemCategory.lightNovel,
                                  onTap: () => setState(
                                    () => _typeFilter =
                                        _typeFilter == ItemCategory.lightNovel
                                        ? null
                                        : ItemCategory.lightNovel,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                CategoryChip(
                                  category: ItemCategory.game,
                                  selected: _typeFilter == ItemCategory.game,
                                  onTap: () => setState(
                                    () => _typeFilter =
                                        _typeFilter == ItemCategory.game
                                        ? null
                                        : ItemCategory.game,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (allTags.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: SizedBox(
                                height: 32,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  children: [
                                    PaperFilterChip(
                                      label: l10n.allTags,
                                      selected: _tagFilter == null,
                                      accent: AppColors.inkPrimary,
                                      onTap: () =>
                                          setState(() => _tagFilter = null),
                                    ),
                                    const SizedBox(width: 6),
                                    PaperFilterChip(
                                      label: l10n.noTags,
                                      selected:
                                          _tagFilter != null &&
                                          _tagFilter!.isEmpty,
                                      accent: AppColors.inkMuted,
                                      onTap: () =>
                                          setState(() => _tagFilter = ''),
                                    ),
                                    for (final t in allTags) ...[
                                      const SizedBox(width: 6),
                                      PaperFilterChip(
                                        label: t,
                                        selected: _tagFilter == t,
                                        accent: AppColors.lightNovel,
                                        onTap: () => setState(
                                          () => _tagFilter = _tagFilter == t
                                              ? null
                                              : t,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 4),
                            child: FolderChipBar(
                              selectedFolderFilter: _folderFilter,
                              onSelected: _setFolderFilter,
                              dropHighlightFolderId: _dropHighlightFolderId,
                              onItemDropped: _dropIntoFolder,
                              onDragEnterFolder: (id) =>
                                  setState(() => _dropHighlightFolderId = id),
                              onDragLeaveFolder: () =>
                                  setState(() => _dropHighlightFolderId = null),
                            ),
                          ),
                        ),
                        if (_hasSearch)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                              child: Text(
                                l10n.searchResultCount(
                                  _searchQuery.trim(),
                                  filtered.length,
                                ),
                                style: AppTypography.micro.copyWith(
                                  color: AppColors.inkMuted,
                                ),
                              ),
                            ),
                          ),
                      ];
                    },
                    body: _buildBody(
                      items: items,
                      folders: folders,
                      filtered: gridItems,
                      layout: layout,
                      sortMode: sortMode,
                      focusedItemId: focusedId,
                    ),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              boxShadow: AppShadows.fab,
            ),
            child: FloatingActionButton.extended(
              onPressed: () => context.push('/search'),
              icon: const Icon(Icons.add),
              label: Text(l10n.addToShelf),
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required List<Item> items,
    required List folders,
    required List<Item> filtered,
    required ({int Function(double width) columns, double aspectRatio}) layout,
    required HomeSortMode sortMode,
    String? focusedItemId,
  }) {
    final store = ref.read(goalSettingsStoreProvider);

    // Shelf must win over mixed-home (manual + 全部). Previously mixed layout
    // always ran first, so wall/shelf + spine/face icons appeared to do nothing.
    if (store.libraryViewMode == 'shelf' && !_selectionMode) {
      if (filtered.isEmpty) return _emptyState();
      final style = store.libraryShelfStyle;
      final density = style == 'spine' ? store.spineDensity : store.homeGridDensity;
      return LibraryBookshelf(
        onShelfDetails: (item) => context.push('/item/${item.id}'),
        key: ValueKey('shelf_${style}_$density'),
        items: filtered,
        density: density,
        shelfStyle: style,
        imageFit: _posterFit,
        focusedItemId: focusedItemId,
        titleSimpToTrad: store.titleSimpToTrad,
        onOpenItem: (item) => openCoverGallery(context, filtered, item,
          (selected) => context.push('/item/${selected.id}')),
        onIncrement: _onIncrement,
        onMenu: _showItemMenu,
        onReorder: (o, n) => _onShelfReorder(o, n, filtered),
      );
    }

    if (_useMixedHome(sortMode)) {
      final cells = buildHomeCells(
        allItems: items,
        folders: ref.read(foldersNotifierProvider),
        typeKey: _typeFilter?.storageKey,
      );
      if (cells.isEmpty) return _emptyState();
      return LayoutBuilder(
        builder: (context, constraints) {
          final cols = layout.columns(constraints.maxWidth);
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              childAspectRatio: layout.aspectRatio,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: cells.length,
            itemBuilder: (_, i) {
              final cell = cells[i];
              return switch (cell) {
                FolderHomeCell(
                  :final folder,
                  :final previewItems,
                  :final count,
                ) =>
                  DragTarget<Item>(
                    onWillAcceptWithDetails: (d) {
                      setState(() => _dropHighlightFolderId = folder.id);
                      return d.data.folderId != folder.id;
                    },
                    onLeave: (_) {
                      if (_dropHighlightFolderId == folder.id) {
                        setState(() => _dropHighlightFolderId = null);
                      }
                    },
                    onAcceptWithDetails: (d) {
                      setState(() => _dropHighlightFolderId = null);
                      _dropIntoFolder(d.data, folder.id);
                    },
                    builder: (context, candidate, rejected) {
                      return FolderTile(
                        folder: folder,
                        previewItems: previewItems,
                        count: count,
                        isDropHighlight:
                            candidate.isNotEmpty ||
                            _dropHighlightFolderId == folder.id,
                        onTap: () => _setFolderFilter(folder.id),
                        onLongPress: () {
                          // folder chip bar already has actions; reuse open via filter
                        },
                      );
                    },
                  ),
                ItemHomeCell(:final item) => _draggableItemCard(item),
              };
            },
          );
        },
      );
    }

    if (filtered.isEmpty) return _emptyState();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = layout.columns(constraints.maxWidth);
        if (_itemListReorder) {
          return ReorderableGridView.count(
            key: ValueKey(
              'reorder_${_folderFilter}_${filtered.map((e) => e.id).join(',')}',
            ),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
            crossAxisCount: cols,
            childAspectRatio: layout.aspectRatio,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            dragStartDelay: const Duration(milliseconds: 280),
            onReorder: (o, n) => _onReorder(o, n, filtered),
            children: [
              for (final item in filtered)
                _itemCard(
                  item,
                  key: ValueKey(item.id),
                  longPressOpensMenu: false,
                ),
            ],
          );
        }
        return GridView.builder(
          key: ValueKey(
            'grid_${sortMode.name}_${filtered.map((e) => e.id).join(',')}',
          ),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            childAspectRatio: layout.aspectRatio,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: filtered.length,
          itemBuilder: (_, i) => sortMode == HomeSortMode.manual
              ? _draggableItemCard(filtered[i])
              : FadeSlideIn(
                  index: i,
                  child: _itemCard(filtered[i], longPressOpensMenu: true),
                ),
        );
      },
    );
  }

  Widget _draggableItemCard(Item item) {
    if (_selectionMode) {
      return _itemCard(item, longPressOpensMenu: false);
    }
    return LongPressDraggable<Item>(
      data: item,
      delay: const Duration(milliseconds: 280),
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 100,
          height: 140,
          child: Opacity(
            opacity: 0.9,
            child: PosterCard(
              item: item,
              density: PosterCardDensity.poster,
              imageFit: _posterFit,
              showIncrement: false,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.35,
        child: _itemCard(item, longPressOpensMenu: true),
      ),
      child: _itemCard(item, longPressOpensMenu: true),
    );
  }

  Widget _itemCard(Item item, {Key? key, required bool longPressOpensMenu}) {
    final imageFit = _posterFit;
    final isKbFocus =
        !_selectionMode && _focusIndex >= 0 && item.id == _focusedItemIdHint;
    if (_selectionMode) {
      final selected = _selectedIds.contains(item.id);
      return Stack(
        fit: StackFit.expand,
        children: [
          PosterCard(
            key: key,
            item: item,
            density: PosterCardDensity.poster,
            imageFit: imageFit,
            selected: selected,
            showIncrement: false,
            onTap: () => _toggleSelect(item.id),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.success
                    : AppColors.paperElevated.withValues(alpha: 0.94),
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.success : AppColors.borderSubtle,
                  width: 1.5,
                ),
                boxShadow: AppShadows.soft,
              ),
              child: Icon(
                selected ? Icons.check : Icons.circle_outlined,
                size: 16,
                color: selected ? Colors.white : AppColors.inkMuted,
              ),
            ),
          ),
        ],
      );
    }
    final card = PosterCard(
      key: key,
      item: item,
      density: PosterCardDensity.poster,
      imageFit: imageFit,
      onTap: () => context.push('/item/${item.id}'),
      onIncrement: () => _onIncrement(item),
      onMenu: () => _showItemMenu(item),
      longPressOpensMenu: longPressOpensMenu,
    );
    if (!isKbFocus) return card;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: card,
    );
  }

  /// Id of the keyboard-focused item in the last built filtered list.
  String? get _focusedItemIdHint {
    // Resolved in build via gridItems; here recompute from current filters.
    final items = ref.read(itemsNotifierProvider);
    final store = ref.read(goalSettingsStoreProvider);
    final filtered = _filterItems(
      items,
      store.homeSortMode,
      sortAscending: store.homeSortAscending,
    );
    if (_focusIndex < 0 || _focusIndex >= filtered.length) return null;
    return filtered[_focusIndex].id;
  }

  Widget _emptyState() {
    final l10n = AppLocalizations.of(context);
    if (_hasSearch) {
      final q = _searchQuery.trim();
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_off, size: 56, color: AppColors.inkMuted),
                const SizedBox(height: 16),
                Text(
                  l10n.noMatchForQuery(q),
                  textAlign: TextAlign.center,
                  style: AppTypography.title.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.tryOtherKeywords,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption,
                ),
                const SizedBox(height: 20),
                OutlinedButton(
                  onPressed: _closeSearch,
                  child: Text(l10n.clearSearch),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => context.push('/search'),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l10n.goAdd),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isFolderEmpty = _folderFilter != null;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          decoration: BoxDecoration(
            color: AppColors.paperElevated,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderSubtle),
            boxShadow: AppShadows.soft,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isFolderEmpty
                    ? Icons.folder_open_outlined
                    : Icons.video_library_outlined,
                size: 56,
                color: AppColors.inkMuted,
              ),
              const SizedBox(height: 16),
              Text(
                isFolderEmpty ? l10n.folderEmptyTitle : l10n.libraryEmptyTitle,
                textAlign: TextAlign.center,
                style: AppTypography.title.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 8),
              Text(
                isFolderEmpty ? l10n.folderEmptyHint : l10n.libraryEmptyHint,
                textAlign: TextAlign.center,
                style: AppTypography.caption,
              ),
              const SizedBox(height: 20),
              if (isFolderEmpty)
                OutlinedButton(
                  onPressed: () => _setFolderFilter(null),
                  child: Text(l10n.viewAll),
                )
              else
                FilledButton.icon(
                  onPressed: () => context.push('/search'),
                  icon: const Icon(Icons.search, size: 18),
                  label: Text(l10n.goSearchAdd),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const _HeaderIcon({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: Icon(icon, color: AppColors.textSecondary),
      onPressed: onTap,
    );
  }
}
