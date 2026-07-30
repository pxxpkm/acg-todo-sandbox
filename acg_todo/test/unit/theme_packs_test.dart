import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_palette.dart';
import 'package:acg_todo/core/theme/app_theme.dart';
import 'package:acg_todo/data/local/goal_settings_store.dart';
import 'package:acg_todo/presentation/providers/theme_provider.dart';

void main() {
  // AppTheme/AppTypography touch google_fonts (ServicesBinding) on build.
  TestWidgetsFlutterBinding.ensureInitialized();
  // Never fetch fonts over HTTP in tests (flutter test forbids real sockets).
  GoogleFonts.config.allowRuntimeFetching = false;

  group('AppThemePacks registry', () {
    test('has 6 packs with unique ids', () {
      expect(AppThemePacks.all.length, 6);
      final ids = AppThemePacks.all.map((p) => p.id).toSet();
      expect(ids.length, 6);
    });

    test('default light/dark packs exist with matching brightness', () {
      expect(AppThemePacks.paper.id, AppThemePacks.defaultLightId);
      expect(AppThemePacks.paper.isDark, isFalse);
      expect(AppThemePacks.night.id, AppThemePacks.defaultDarkId);
      expect(AppThemePacks.night.isDark, isTrue);
    });

    test('every pack renders a ThemeData without throwing', () {
      // google_fonts' async loader rethrows in the test zone (no bundled font
      // assets; real sockets are banned). Swallow font-loading noise inside
      // this guarded zone; anything else must still fail the test.
      final swallowed = <Object>[];
      runZonedGuarded(() {
        for (final pack in AppThemePacks.all) {
          final theme = AppTheme.fromPack(pack);
          expect(theme.brightness, pack.brightness);
          expect(theme.scaffoldBackgroundColor, pack.palette.bg);
          expect(theme.colorScheme.primary, pack.palette.accent);
        }
      }, (e, st) => swallowed.add(e));
      final nonFontErrors = swallowed.where(
        (e) => !'$e'.toLowerCase().contains('font'),
      );
      expect(nonFontErrors, isEmpty, reason: '$nonFontErrors');
    });

    test('byId falls back to brightness default on unknown id', () {
      expect(
        AppThemePacks.byId('nope', fallback: Brightness.light).id,
        'paper',
      );
      expect(AppThemePacks.byId('nope', fallback: Brightness.dark).id, 'night');
      expect(AppThemePacks.byId(null, fallback: Brightness.dark).id, 'night');
      expect(AppThemePacks.byId('mori', fallback: Brightness.dark).id, 'mori');
    });

    test('at least two dark packs (dark is a first-class theme)', () {
      expect(
        AppThemePacks.all.where((p) => p.isDark).length,
        greaterThanOrEqualTo(2),
      );
    });
  });

  group('AppColors facade', () {
    tearDown(AppColors.reset);

    test('bindPack swaps every token', () {
      final before = AppColors.paperBg;
      AppColors.bindPack(AppThemePacks.night);
      expect(AppColors.paperBg, AppThemePacks.night.palette.bg);
      expect(AppColors.inkPrimary, AppThemePacks.night.palette.inkPrimary);
      expect(AppColors.anime, AppThemePacks.night.palette.anime);
      AppColors.reset();
      expect(AppColors.paperBg, before);
    });
  });

  group('resolveThemePack', () {
    late Box box;
    late GoalSettingsStore store;

    setUp(() async {
      Hive.init('./.dart_tool/test_hive_theme');
      box = await Hive.openBox(
        'theme_test_${DateTime.now().microsecondsSinceEpoch}',
      );
      store = GoalSettingsStore(box);
    });

    tearDown(() async {
      await box.clear();
      await box.close();
    });

    test(
      'defaults: system mode → platform decides (light=paper, dark=night)',
      () {
        expect(resolveThemePack(store, Brightness.light).id, 'paper');
        expect(resolveThemePack(store, Brightness.dark).id, 'night');
      },
    );

    test('manual mode uses theme_pack and ignores platform', () async {
      await store.setThemeMode('manual');
      await store.setThemePackId('sakura');
      expect(resolveThemePack(store, Brightness.dark).id, 'sakura');
      expect(resolveThemePack(store, Brightness.light).id, 'sakura');
    });

    test('system mode respects per-brightness memory packs', () async {
      await store.setThemeLightPackId('mori');
      await store.setThemeDarkPackId('ink');
      expect(resolveThemePack(store, Brightness.light).id, 'mori');
      expect(resolveThemePack(store, Brightness.dark).id, 'ink');
    });

    test('legacy fixed-light migrates to manual + light memory pack', () async {
      await box.put('theme_mode', 'light');
      await box.put('theme_light_pack', 'sakura');
      expect(store.themeMode, 'manual');
      expect(store.themePackId, 'sakura');
      expect(resolveThemePack(store, Brightness.dark).id, 'sakura');
    });

    test('legacy fixed-dark migrates to manual + dark memory pack', () async {
      await box.put('theme_mode', 'dark');
      await box.put('theme_dark_pack', 'ink');
      expect(store.themeMode, 'manual');
      expect(store.themePackId, 'ink');
      expect(resolveThemePack(store, Brightness.light).id, 'ink');
    });

    test('unknown stored id falls back safely', () async {
      await store.setThemeMode('manual');
      await store.setThemePackId('ghost');
      expect(resolveThemePack(store, Brightness.dark).id, 'paper');
      await store.setThemeMode('system');
      await store.setThemeLightPackId('ghost');
      expect(resolveThemePack(store, Brightness.light).id, 'paper');
      await store.setThemeDarkPackId('ghost');
      expect(resolveThemePack(store, Brightness.dark).id, 'night');
    });
  });

  group('theme settings persistence', () {
    late Box box;
    late GoalSettingsStore store;

    setUp(() async {
      Hive.init('./.dart_tool/test_hive_theme2');
      box = await Hive.openBox(
        'theme_test_${DateTime.now().microsecondsSinceEpoch}',
      );
      store = GoalSettingsStore(box);
    });

    tearDown(() async {
      await box.clear();
      await box.close();
    });

    test('round-trips via exportForBackup / loadFromBundle', () async {
      await store.setThemeMode('manual');
      await store.setThemePackId('dune');
      await store.setThemeLightPackId('mori');
      await store.setThemeDarkPackId('ink');
      final bundle = store.exportForBackup();
      final ui = bundle['ui'] as Map;
      expect(ui['theme_mode'], 'manual');
      expect(ui['theme_pack'], 'dune');
      expect(ui['theme_light_pack'], 'mori');
      expect(ui['theme_dark_pack'], 'ink');

      final box2 = await Hive.openBox(
        'theme_test_${DateTime.now().microsecondsSinceEpoch}b',
      );
      final store2 = GoalSettingsStore(box2);
      store2.loadFromBundle(bundle);
      expect(store2.themeMode, 'manual');
      expect(store2.themePackId, 'dune');
      expect(store2.themeLightPackId, 'mori');
      expect(store2.themeDarkPackId, 'ink');
      await box2.clear();
      await box2.close();
    });
  });
}
