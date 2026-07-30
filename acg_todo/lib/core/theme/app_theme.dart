import 'package:flutter/material.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_palette.dart';
import 'package:acg_todo/core/theme/app_typography.dart';

class AppTheme {
  /// Build a [ThemeData] from a hand-tuned [AppThemePack].
  static ThemeData fromPack(AppThemePack pack) {
    final AppPalette p = pack.palette;
    final bool dark = pack.isDark;
    final Color onAccent =
        ThemeData.estimateBrightnessForColor(p.accent) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final Color onAccent2 =
        ThemeData.estimateBrightnessForColor(p.accent2) == Brightness.dark
        ? Colors.white
        : Colors.black;

    final base = ThemeData(
      useMaterial3: true,
      brightness: pack.brightness,
      scaffoldBackgroundColor: p.bg,
      fontFamily: AppTypography.sansFamily,
    );

    return base.copyWith(
      colorScheme: ColorScheme(
        brightness: pack.brightness,
        primary: p.accent,
        onPrimary: onAccent,
        secondary: p.accent2,
        onSecondary: onAccent2,
        surface: p.surface,
        onSurface: p.inkPrimary,
        error: p.danger,
        onError: dark ? Colors.black : Colors.white,
        outline: p.border,
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.display,
        displayMedium: AppTypography.display,
        displaySmall: AppTypography.title,
        headlineLarge: AppTypography.display,
        headlineMedium: AppTypography.title,
        headlineSmall: AppTypography.title,
        titleLarge: AppTypography.title,
        titleMedium: AppTypography.body.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        titleSmall: AppTypography.body.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: AppTypography.body,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.caption,
        labelLarge: AppTypography.body.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        labelMedium: AppTypography.caption,
        labelSmall: AppTypography.micro,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.surface,
        foregroundColor: p.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: dark ? 0 : 0.5,
        centerTitle: false,
        titleTextStyle: AppTypography.title,
        iconTheme: IconThemeData(color: p.inkSecondary),
      ),
      cardTheme: CardThemeData(
        color: p.elevated,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface,
        selectedColor: p.accent.withValues(alpha: 0.15),
        disabledColor: p.divider,
        labelStyle: AppTypography.caption.copyWith(color: p.inkPrimary),
        secondaryLabelStyle: AppTypography.caption.copyWith(
          color: p.inkPrimary,
        ),
        side: BorderSide(color: p.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: onAccent,
        elevation: 4,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.inkPrimary,
        contentTextStyle: AppTypography.body.copyWith(
          color: dark ? p.bg : Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.elevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: AppTypography.title,
        contentTextStyle: AppTypography.body,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.elevated,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.elevated,
        hintStyle: AppTypography.body.copyWith(color: p.inkMuted),
        labelStyle: AppTypography.caption,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.accent,
        linearTrackColor: p.divider,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.inkSecondary,
        textColor: p.inkPrimary,
      ),
      iconTheme: IconThemeData(color: p.inkSecondary),
    );
  }

  /// Theme for the currently bound pack (legacy callers/tests).
  static ThemeData get light => fromPack(AppColors.currentPack);
}
