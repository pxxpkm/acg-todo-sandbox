import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:acg_todo/core/theme/app_palette.dart';
import 'package:acg_todo/data/local/goal_settings_store.dart';

/// Bump after writing theme settings so the root rebuilds with the new pack.
final themeTickProvider = StateProvider<int>((ref) => 0);

/// Resolve which pack should be active right now.
///
/// - `manual` (一撳即用): whatever pack the user last tapped
///   ([GoalSettingsStore.themePackId]).
/// - `system`: platform brightness (web: browser `prefers-color-scheme`)
///   picks between the per-brightness memory packs
///   ([GoalSettingsStore.themeLightPackId] / [GoalSettingsStore.themeDarkPackId]).
AppThemePack resolveThemePack(
  GoalSettingsStore store,
  Brightness platformBrightness,
) {
  if (store.themeMode == 'manual') {
    return AppThemePacks.byId(store.themePackId, fallback: Brightness.light);
  }
  final id = platformBrightness == Brightness.dark
      ? store.themeDarkPackId
      : store.themeLightPackId;
  return AppThemePacks.byId(id, fallback: platformBrightness);
}
