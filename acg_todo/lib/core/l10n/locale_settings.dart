import 'package:flutter/material.dart';

import 'package:acg_todo/data/local/goal_settings_store.dart';
import 'package:acg_todo/domain/entities/folder.dart';
import 'package:acg_todo/domain/entities/pin_tier.dart';
import 'package:acg_todo/domain/entities/system_folders.dart';
import 'package:acg_todo/domain/services/item_sort_service.dart';
import 'package:acg_todo/l10n/app_localizations.dart';

/// Map stored preference + platform locales → app [Locale].
///
/// - `system` (default): any `zh*` → Traditional Chinese pack (`zh`); else `en`
/// - `en` / `zh`: forced
Locale resolveAppLocale(
  GoalSettingsStore store, {
  List<Locale>? platformLocales,
}) {
  final mode = store.appLocaleMode;
  if (mode == 'en') return const Locale('en');
  if (mode == 'zh') return const Locale('zh');

  final locales = platformLocales ?? WidgetsBinding.instance.platformDispatcher.locales;
  for (final loc in locales) {
    if (loc.languageCode == 'zh') return const Locale('zh');
  }
  return const Locale('en');
}

/// For MaterialApp: pick supported locale from device list when mode is system.
Locale? localeListResolution(
  List<Locale>? locales,
  Iterable<Locale> supported,
  GoalSettingsStore store,
) {
  if (store.appLocaleMode == 'en') return const Locale('en');
  if (store.appLocaleMode == 'zh') return const Locale('zh');
  if (locales == null || locales.isEmpty) return const Locale('en');
  for (final loc in locales) {
    if (loc.languageCode == 'zh') return const Locale('zh');
  }
  return const Locale('en');
}

String localeModeLabel(AppLocalizations l10n, String mode) {
  switch (mode) {
    case 'en':
      return l10n.languageEn;
    case 'zh':
      return l10n.languageZh;
    default:
      return l10n.languageSystem;
  }
}

/// Localized [HomeSortMode] labels (domain keeps Chinese fallback for tests).
String sortModeLabel(AppLocalizations l10n, HomeSortMode mode) {
  switch (mode) {
    case HomeSortMode.manual:
      return l10n.sortManual;
    case HomeSortMode.deadline:
      return l10n.sortDeadline;
    case HomeSortMode.updated:
      return l10n.sortUpdated;
    case HomeSortMode.created:
      return l10n.sortCreated;
    case HomeSortMode.title:
      return l10n.sortTitle;
    case HomeSortMode.siteScore:
      return l10n.sortSiteScore;
    case HomeSortMode.myScore:
      return l10n.sortMyScore;
    case HomeSortMode.progress:
      return l10n.sortProgress;
  }
}

String statusLabel(AppLocalizations l10n, String status) {
  switch (status) {
    case 'completed':
      return l10n.statusCompleted;
    case 'paused':
      return l10n.statusPaused;
    case 'dropped':
      return l10n.statusDropped;
    default:
      return l10n.statusInProgress;
  }
}

String pinTierLabel(AppLocalizations l10n, PinTier tier) {
  switch (tier) {
    case PinTier.watching:
      return l10n.pinWatching;
    case PinTier.priority:
      return l10n.pinPriority;
    case PinTier.none:
      return l10n.pinNone;
  }
}

/// Map stored / default Chinese unit labels to current locale.
String displayUnitLabel(AppLocalizations l10n, String raw) {
  switch (raw) {
    case '集':
      return l10n.unitEp;
    case '章':
      return l10n.unitCh;
    case '卷':
      return l10n.unitVol;
    default:
      return raw;
  }
}

String formatCountdownL10n(AppLocalizations l10n, DateTime deadline) {
  final now = DateTime.now();
  final deadlineDate = DateTime(deadline.year, deadline.month, deadline.day);
  final nowDate = DateTime(now.year, now.month, now.day);
  final days = deadlineDate.difference(nowDate).inDays;
  if (days < 0) return l10n.countdownOverdue;
  if (days == 0) return l10n.countdownToday;
  if (days == 1) return l10n.countdownTomorrow;
  return l10n.countdownInDays(days);
}

String gachaFlavorL10n(AppLocalizations l10n, String rarityName) {
  switch (rarityName) {
    case 'n':
      return l10n.gachaFlavorN;
    case 'r':
      return l10n.gachaFlavorR;
    case 'sr':
      return l10n.gachaFlavorSr;
    case 'ssr':
      return l10n.gachaFlavorSsr;
    default:
      return rarityName;
  }
}

/// Localize [GoalPeriodProgress.id] labels from multi_goal_service.
String goalPeriodLabel(
  AppLocalizations l10n,
  String id, {
  int? rollingDays,
}) {
  switch (id) {
    case 'day':
      return l10n.goalPeriodDay;
    case 'rolling':
      return l10n.goalPeriodRolling(rollingDays ?? 7);
    case 'month':
      return l10n.goalPeriodMonth;
    case 'year':
      return l10n.goalPeriodYear;
    default:
      return id;
  }
}

/// Display name for a folder; system folders resolve via l10n.
///
/// Storage may keep Chinese [SystemFolders.completedName]; UI must not show it
/// raw when the app locale is English.
String displayFolderName(AppLocalizations l10n, Folder folder) {
  if (folder.id == SystemFolders.completedId ||
      folder.name == SystemFolders.completedName) {
    return l10n.statusCompleted;
  }
  return folder.name;
}

String displayFolderNameById(
  AppLocalizations l10n, {
  required String? folderId,
  required String? storedName,
}) {
  if (folderId == SystemFolders.completedId ||
      storedName == SystemFolders.completedName) {
    return l10n.statusCompleted;
  }
  return storedName ?? l10n.uncategorized;
}

/// Localized theme pack name by pack [id] (paper/night/ink/sakura/mori/dune).
String themePackLabel(AppLocalizations l10n, String id) {
  switch (id) {
    case 'paper':
      return l10n.themePackPaper;
    case 'night':
      return l10n.themePackNight;
    case 'ink':
      return l10n.themePackInk;
    case 'sakura':
      return l10n.themePackSakura;
    case 'mori':
      return l10n.themePackMori;
    case 'dune':
      return l10n.themePackDune;
    default:
      return id;
  }
}
