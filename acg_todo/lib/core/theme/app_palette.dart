import 'package:flutter/material.dart';

/// Semantic color tokens for one theme pack.
///
/// Hand-tuned (not algorithm-generated) — each pack carries full surface,
/// ink, border, accent, category and semantic colors. Widgets should never
/// reference this directly; they read [AppColors] which binds [_current].
class AppPalette {
  final Color bg;
  final Color bgEnd;
  final Color surface;
  final Color elevated;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color divider;
  final Color border;
  final Color accent;
  final Color accent2;
  final Color anime;
  final Color manga;
  final Color lightNovel;
  final Color game;
  final Color success;
  final Color warning;
  final Color danger;

  const AppPalette({
    required this.bg,
    required this.bgEnd,
    required this.surface,
    required this.elevated,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.divider,
    required this.border,
    required this.accent,
    required this.accent2,
    required this.anime,
    required this.manga,
    required this.lightNovel,
    required this.game,
    required this.success,
    required this.warning,
    required this.danger,
  });
}

/// A named, selectable theme: palette + brightness + label.
class AppThemePack {
  final String id;
  final String label;
  final Brightness brightness;
  final AppPalette palette;

  const AppThemePack({
    required this.id,
    required this.label,
    required this.brightness,
    required this.palette,
  });

  bool get isDark => brightness == Brightness.dark;
}

/// Registry of selectable theme packs (order = picker order).
class AppThemePacks {
  static const defaultLightId = 'paper';
  static const defaultDarkId = 'night';

  /// 紙 Paper — warm gallery default (the original v1 theme).
  static const paper = AppThemePack(
    id: defaultLightId,
    label: '紙 Paper',
    brightness: Brightness.light,
    palette: AppPalette(
      bg: Color(0xFFF6F1E8),
      bgEnd: Color(0xFFEFE6D8),
      surface: Color(0xFFFFFBF5),
      elevated: Color(0xFFFFFFFF),
      inkPrimary: Color(0xFF1F1A12),
      inkSecondary: Color(0xFF5A4E40),
      inkMuted: Color(0xFF7A6E5E),
      divider: Color(0xFFE8DFD0),
      border: Color(0xFFE0D5C4),
      accent: Color(0xFFD6455D),
      accent2: Color(0xFF2A9BB5),
      anime: Color(0xFFD6455D),
      manga: Color(0xFF2A9BB5),
      lightNovel: Color(0xFFD4920A),
      game: Color(0xFF7B5EA7),
      success: Color(0xFF3D9B6E),
      warning: Color(0xFFD4A017),
      danger: Color(0xFFC94C4C),
    ),
  );

  /// 夜 Night — warm theater dark; amber accent.
  static const night = AppThemePack(
    id: defaultDarkId,
    label: '夜 Night',
    brightness: Brightness.dark,
    palette: AppPalette(
      bg: Color(0xFF161310),
      bgEnd: Color(0xFF100E0C),
      surface: Color(0xFF201C18),
      elevated: Color(0xFF2A2520),
      inkPrimary: Color(0xFFF2EAE0),
      inkSecondary: Color(0xFFC9BDB0),
      inkMuted: Color(0xFF9C8F82),
      divider: Color(0xFF332C26),
      border: Color(0xFF3D352D),
      accent: Color(0xFFE8B34C),
      accent2: Color(0xFF4FB3C7),
      anime: Color(0xFFE0566E),
      manga: Color(0xFF4FB3C7),
      lightNovel: Color(0xFFE0A428),
      game: Color(0xFF9B7FC4),
      success: Color(0xFF5CB98A),
      warning: Color(0xFFE0B84A),
      danger: Color(0xFFE06767),
    ),
  );

  /// 墨 Ink — cold blue-charcoal dark; ice-blue accent.
  static const ink = AppThemePack(
    id: 'ink',
    label: '墨 Ink',
    brightness: Brightness.dark,
    palette: AppPalette(
      bg: Color(0xFF0F1318),
      bgEnd: Color(0xFF0B0E12),
      surface: Color(0xFF161B22),
      elevated: Color(0xFF1D232C),
      inkPrimary: Color(0xFFEDF1F5),
      inkSecondary: Color(0xFFB8C2CC),
      inkMuted: Color(0xFF8694A1),
      divider: Color(0xFF27303B),
      border: Color(0xFF2E3946),
      accent: Color(0xFF6CB6FF),
      accent2: Color(0xFF7EE0D2),
      anime: Color(0xFFFF6B81),
      manga: Color(0xFF5AC8E0),
      lightNovel: Color(0xFFF0B429),
      game: Color(0xFFA68CD9),
      success: Color(0xFF63C78F),
      warning: Color(0xFFE5B94E),
      danger: Color(0xFFE56969),
    ),
  );

  /// 櫻 Sakura — light pink cream; rose accent.
  static const sakura = AppThemePack(
    id: 'sakura',
    label: '櫻 Sakura',
    brightness: Brightness.light,
    palette: AppPalette(
      bg: Color(0xFFFBF1F3),
      bgEnd: Color(0xFFF8E2E8),
      surface: Color(0xFFFFFAFB),
      elevated: Color(0xFFFFFFFF),
      inkPrimary: Color(0xFF2E1F23),
      inkSecondary: Color(0xFF6B5560),
      inkMuted: Color(0xFF93808A),
      divider: Color(0xFFF0DEE2),
      border: Color(0xFFE8D2D8),
      accent: Color(0xFFD64F72),
      accent2: Color(0xFF3AA0A8),
      anime: Color(0xFFD64F72),
      manga: Color(0xFF3AA0A8),
      lightNovel: Color(0xFFCE8E1E),
      game: Color(0xFF8663B8),
      success: Color(0xFF3D9B6E),
      warning: Color(0xFFD4A017),
      danger: Color(0xFFC94C4C),
    ),
  );

  /// 森 Mori — matcha milk white; deep green accent.
  static const mori = AppThemePack(
    id: 'mori',
    label: '森 Mori',
    brightness: Brightness.light,
    palette: AppPalette(
      bg: Color(0xFFEFF7EA),
      bgEnd: Color(0xFFE2EFD8),
      surface: Color(0xFFFAFBF6),
      elevated: Color(0xFFFFFFFF),
      inkPrimary: Color(0xFF1D211A),
      inkSecondary: Color(0xFF55604C),
      inkMuted: Color(0xFF77816B),
      divider: Color(0xFFE2E7D5),
      border: Color(0xFFD7DDC8),
      accent: Color(0xFF4F7E4D),
      accent2: Color(0xFF2E8B8B),
      anime: Color(0xFFC94F5D),
      manga: Color(0xFF2E8B9E),
      lightNovel: Color(0xFFC28A0A),
      game: Color(0xFF6F5BA7),
      success: Color(0xFF4F9E63),
      warning: Color(0xFFC79812),
      danger: Color(0xFFBC4747),
    ),
  );

  /// 砂 Dune — cool slate gray; terracotta accent.
  static const dune = AppThemePack(
    id: 'dune',
    label: '砂 Dune',
    brightness: Brightness.light,
    palette: AppPalette(
      bg: Color(0xFFF0F2F4),
      bgEnd: Color(0xFFE5E8EC),
      surface: Color(0xFFFBF9F7),
      elevated: Color(0xFFFFFFFF),
      inkPrimary: Color(0xFF232120),
      inkSecondary: Color(0xFF5E5751),
      inkMuted: Color(0xFF817872),
      divider: Color(0xFFE6E1DA),
      border: Color(0xFFDBD4CB),
      accent: Color(0xFFC96F3B),
      accent2: Color(0xFF4A7E8C),
      anime: Color(0xFFD2555F),
      manga: Color(0xFF3E8CA0),
      lightNovel: Color(0xFFCE9212),
      game: Color(0xFF7D64AE),
      success: Color(0xFF4E9463),
      warning: Color(0xFFCE9F1B),
      danger: Color(0xFFC25050),
    ),
  );

  static const List<AppThemePack> all = [paper, night, ink, sakura, mori, dune];

  static AppThemePack byId(String? id, {required Brightness fallback}) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return fallback == Brightness.dark ? night : paper;
  }
}
