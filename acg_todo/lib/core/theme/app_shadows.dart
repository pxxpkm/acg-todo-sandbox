import 'package:flutter/material.dart';

import 'package:acg_todo/core/theme/app_colors.dart';

class AppShadows {
  static bool get _dark => AppColors.currentPack.isDark;

  // Light: warm ink-tinted shadows. Dark: deeper black, softer blur
  // (colored shadows look muddy on dark surfaces).
  static List<BoxShadow> get card => _dark
      ? const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x1A2C2416),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ];

  static List<BoxShadow> get soft => _dark
      ? const [
          BoxShadow(
            color: Color(0x4D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x122C2416),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ];

  static List<BoxShadow> get fab => _dark
      ? const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x332C2416),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ];

  /// Upward shadow for bottom bars (detail page sticky action bar).
  static List<BoxShadow> get topBar => _dark
      ? const [
          BoxShadow(
            color: Color(0x73000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x122C2416),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ];

  /// Hover lift for poster cards (web).
  static List<BoxShadow> get hoverLift => _dark
      ? const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x2E2C2416),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ];
}
