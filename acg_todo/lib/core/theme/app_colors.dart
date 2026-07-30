import 'package:flutter/material.dart';

import 'package:acg_todo/core/theme/app_palette.dart';

/// Theme-driven color facade (was: static paper constants).
///
/// All tokens resolve through [_current]; widgets keep referencing
/// `AppColors.xxx` unchanged. Rebind via [bind] before a root rebuild
/// (see `main.dart` + `theme_provider.dart`); tests may use [reset].
class AppColors {
  static AppThemePack _currentPack = AppThemePacks.paper;

  /// The theme pack every token currently resolves to.
  static AppThemePack get currentPack => _currentPack;

  /// The palette every token currently resolves to.
  static AppPalette get current => _currentPack.palette;

  /// Point every token at [pack]. Call before rebuilding the root
  /// [MaterialApp]; existing widgets pick colors up on their next build.
  static void bindPack(AppThemePack pack) {
    _currentPack = pack;
  }

  /// Restore the default paper pack (test isolation).
  static void reset() {
    _currentPack = AppThemePacks.paper;
  }

  // Paper base
  static Color get paperBg => _currentPack.palette.bg;
  static Color get paperSurface => _currentPack.palette.surface;
  static Color get paperElevated => _currentPack.palette.elevated;
  static Color get inkPrimary => _currentPack.palette.inkPrimary;
  static Color get inkSecondary => _currentPack.palette.inkSecondary;
  static Color get inkMuted => _currentPack.palette.inkMuted;
  static Color get divider => _currentPack.palette.divider;
  static Color get borderSubtle => _currentPack.palette.border;

  // Compatibility aliases (legacy names)
  static Color get backgroundStart => paperBg;
  static Color get backgroundEnd => _currentPack.palette.bgEnd;
  static Color get surface => paperSurface;
  static Color get textPrimary => inkPrimary;
  static Color get textSecondary => inkSecondary;
  static Color get textMuted => inkMuted;

  // Theme accents
  static Color get accent => _currentPack.palette.accent;
  static Color get accent2 => _currentPack.palette.accent2;

  // Category accents
  static Color get anime => _currentPack.palette.anime;
  static Color get manga => _currentPack.palette.manga;
  static Color get lightNovel => _currentPack.palette.lightNovel;
  static Color get game => _currentPack.palette.game;

  // Semantic
  static Color get success => _currentPack.palette.success;
  static Color get warning => _currentPack.palette.warning;
  static Color get danger => _currentPack.palette.danger;

  static LinearGradient get backgroundGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundStart, backgroundEnd],
  );

  static Color getTypeColor(String type) {
    switch (type) {
      case 'anime':
        return anime;
      case 'manga':
        return manga;
      case 'light_novel':
        return lightNovel;
      case 'game':
        return game;
      default:
        return textSecondary;
    }
  }
}
