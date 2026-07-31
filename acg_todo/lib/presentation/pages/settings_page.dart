import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:acg_todo/core/constants.dart';
import 'package:acg_todo/core/l10n/locale_settings.dart';
import 'package:acg_todo/core/notifications/web_browser_notification.dart';
import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_palette.dart';
import 'package:acg_todo/core/theme/app_scaffold.dart';
import 'package:acg_todo/core/utils/web_hard_reload.dart';
import 'package:acg_todo/data/local/hive_cache.dart';
import 'package:acg_todo/data/local/library_backend_info.dart';
import 'package:acg_todo/domain/services/reminder_types.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/bangumi_provider.dart';
import 'package:acg_todo/presentation/providers/daily_goal_provider.dart';
import 'package:acg_todo/presentation/providers/folders_provider.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/providers/notification_providers.dart';
import 'package:acg_todo/presentation/providers/repository_providers.dart';
import 'package:acg_todo/presentation/providers/theme_provider.dart';
import 'package:acg_todo/presentation/widgets/backup_import_sheet.dart';
import 'package:acg_todo/presentation/widgets/hive_to_server_migrate_sheet.dart';
import 'package:acg_todo/presentation/widgets/storage_mode_banner.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _tokenController = TextEditingController();
  bool _obscureToken = true;

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _verifyToken() async {
    final token = _tokenController.text.trim();
    if (token.isEmpty) return;
    await ref.read(bangumiNotifierProvider.notifier).verifyAndSaveToken(token);
  }

  String _bangumiErrorText(AppLocalizations l10n, String code) {
    if (code == 'bangumi_verify_failed') return l10n.bangumiVerifyFailed;
    if (code.startsWith('bangumi_verify_failed_detail:')) {
      return l10n.bangumiVerifyFailedDetail(
        code.substring('bangumi_verify_failed_detail:'.length),
      );
    }
    if (code.startsWith('bangumi_import_failed:')) {
      return l10n.bangumiImportFailed(
        code.substring('bangumi_import_failed:'.length),
      );
    }
    return code;
  }

  String _backupSubtitle(AppLocalizations l10n) {
    final store = ref.read(goalSettingsStoreProvider);
    final backend = ref.read(libraryBackendInfoProvider);
    final hiveHint = backend.isServer ? '' : l10n.backupHiveHint;
    final at = store.lastBackupAt;
    if (at == null) {
      return l10n.backupNeverExported(hiveHint);
    }
    final local = at.toLocal();
    final stamp =
        '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    final days = DateTime.now().difference(at).inDays;
    final stale = days >= 14 ? l10n.backupStaleHint : '';
    return l10n.backupLastExported(stamp, stale, hiveHint);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bangumiState = ref.watch(bangumiNotifierProvider);
    final backend = ref.watch(libraryBackendInfoProvider);
    ref.watch(dailyGoalTickProvider);
    final tokenStore = ref.watch(bangumiTokenStoreProvider);

    return AppScaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StorageModeBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (context.canPop())
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => context.pop(),
                    ),
                  Text(
                    l10n.navSettings,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _SectionTitle(title: l10n.sectionStorage),
                  const SizedBox(height: 8),
                  _SettingTile(
                    title: backend.isServer
                        ? l10n.backendServerTitle
                        : l10n.backendHiveTitle,
                    subtitle: backend.isServer
                        ? (backend.dbPath != null && backend.dbPath!.isNotEmpty
                              ? backend.dbPath!
                              : backend.detail)
                        : l10n.backendHiveDetail,
                    icon: backend.isServer
                        ? Icons.storage_outlined
                        : Icons.web_asset_outlined,
                    onTap: () {},
                  ),
                  const SizedBox(height: 32),

                  _SectionTitle(title: l10n.sectionBangumi),
                  const SizedBox(height: 8),

                  if (bangumiState.isVerified) ...[
                    Material(
                      color: AppColors.paperElevated,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        leading: Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                        ),
                        title: Text(
                          l10n.bangumiLinked(bangumiState.username ?? ''),
                        ),
                        subtitle: Text(
                          l10n.bangumiTapUnlink,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () => ref
                            .read(bangumiNotifierProvider.notifier)
                            .clearToken(),
                      ),
                    ),
                    if (tokenStore.canPersistToDisk) ...[
                      const SizedBox(height: 8),
                      Material(
                        color: AppColors.paperElevated,
                        borderRadius: BorderRadius.circular(12),
                        child: SwitchListTile(
                          secondary: Icon(
                            Icons.save_outlined,
                            color: AppColors.manga,
                          ),
                          title: Text(l10n.tokenSaveToDisk),
                          subtitle: Text(
                            tokenStore.persistToDisk
                                ? l10n.tokenPersistOn
                                : l10n.tokenPersistOff,
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                          value: tokenStore.persistToDisk,
                          onChanged: (v) async {
                            await tokenStore.setPersistToDisk(v);
                            ref.read(dailyGoalTickProvider.notifier).state++;
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  v
                                      ? l10n.tokenSavedToDisk
                                      : l10n.tokenBrowserOnly,
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Material(
                      color: AppColors.paperElevated,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        leading: Icon(Icons.download, color: AppColors.game),
                        title: Text(l10n.importBangumiCollection),
                        subtitle: Text(
                          l10n.importBangumiCollectionHint,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () => context.push('/import-collection'),
                      ),
                    ),
                  ] else ...[
                    Material(
                      color: AppColors.paperElevated,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _tokenController,
                              obscureText: _obscureToken,
                              decoration: InputDecoration(
                                labelText: l10n.bangumiTokenLabel,
                                hintText: l10n.bangumiTokenHint,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureToken
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscureToken = !_obscureToken,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: AppColors.paperElevated,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 44,
                              child: ElevatedButton(
                                onPressed: bangumiState.isLoading
                                    ? null
                                    : _verifyToken,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.lightNovel,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: bangumiState.isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        l10n.verifyAndLink,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                            if (bangumiState.error != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _bangumiErrorText(l10n, bangumiState.error!),
                                style: TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              l10n.bangumiTokenHelp,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  _SectionTitle(title: l10n.sectionGoals),
                  const SizedBox(height: 8),
                  const _MultiGoalSettings(),
                  const SizedBox(height: 32),

                  _SectionTitle(title: l10n.sectionTheme),
                  const SizedBox(height: 8),
                  const _ThemeSettingsPanel(),
                  const SizedBox(height: 32),

                  _SectionTitle(title: l10n.language),
                  const SizedBox(height: 8),
                  const _LanguageSettingsPanel(),
                  const SizedBox(height: 32),

                  _SectionTitle(title: l10n.sectionHomeLook),
                  const SizedBox(height: 8),
                  const _HomeDensitySetting(),
                  const SizedBox(height: 32),

                  _SectionTitle(title: l10n.sectionSearch),
                  const SizedBox(height: 8),
                  const _SearchT2sSetting(),
                  const SizedBox(height: 8),
                  const _TitleS2tSetting(),
                  const SizedBox(height: 32),

                  _SectionTitle(title: l10n.sectionNotifications),
                  const SizedBox(height: 8),
                  const _NotificationSettingsPanel(),
                  const SizedBox(height: 32),

                  _SectionTitle(title: l10n.sectionData),
                  const SizedBox(height: 8),
                  if (backend.isServer) ...[
                    Builder(
                      builder: (context) {
                        final hive = ref.watch(hiveCacheProvider);
                        final counts = ref
                            .read(libraryBackupRepositoryProvider)
                            .hiveSnapshotCounts(hive);
                        final canMigrate = !counts.isEmpty;
                        return _SettingTile(
                          title: l10n.migrateHiveToServer,
                          subtitle: canMigrate
                              ? l10n.migrateHiveDetail(
                                  counts.itemCount,
                                  counts.folderCount,
                                )
                              : l10n.migrateHiveEmpty,
                          icon: Icons.cloud_upload_outlined,
                          onTap: canMigrate
                              ? () => showHiveToServerMigrateSheet(context)
                              : () {},
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                  _SettingTile(
                    title: l10n.exportBackup,
                    subtitle: _backupSubtitle(l10n),
                    icon: Icons.download_outlined,
                    onTap: () => exportLibraryBackup(ref, context),
                  ),
                  const SizedBox(height: 8),
                  _SettingTile(
                    title: l10n.importBackup,
                    subtitle: l10n.importBackupHint,
                    icon: Icons.upload_outlined,
                    onTap: () => showBackupImportSheet(context),
                  ),
                  const SizedBox(height: 8),
                  _SettingTile(
                    title: l10n.clearLocalItems,
                    subtitle: backend.isServer
                        ? l10n.clearLocalItemsServerHint
                        : l10n.clearLocalItemsHiveHint,
                    icon: Icons.delete_sweep_outlined,
                    onTap: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(l10n.clearLocalItemsTitle),
                          content: Text(
                            backend.isServer
                                ? l10n.clearLocalItemsServerBody
                                : l10n.clearLocalItemsHiveBody,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(l10n.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.danger,
                              ),
                              child: Text(l10n.clear),
                            ),
                          ],
                        ),
                      );
                      if (ok != true || !context.mounted) return;
                      await ref
                          .read(libraryBackupRepositoryProvider)
                          .clearLibraryItems();
                      ref.invalidate(itemsNotifierProvider);
                      ref.invalidate(foldersNotifierProvider);
                      ref.invalidate(multiGoalProvider);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.clearedLocalItems)),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  _SectionTitle(title: l10n.sectionAbout),
                  const SizedBox(height: 8),
                  _SettingTile(
                    title: l10n.dataSources,
                    subtitle: l10n.dataSourcesValue,
                    icon: Icons.source_outlined,
                    onTap: () {},
                  ),
                  const SizedBox(height: 8),
                  _SettingTile(
                    title: l10n.openSource,
                    subtitle: l10n.openSourceHint,
                    icon: Icons.code_outlined,
                    onTap: () async {
                      final uri = Uri.parse(kGithubRepoUrl);
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _SettingTile(
                    title: l10n.version,
                    subtitle: '1.1.0+2',
                    icon: Icons.info_outlined,
                    onTap: () {},
                  ),
                  if (kIsWeb) ...[
                    const SizedBox(height: 8),
                    _SettingTile(
                      title: l10n.hardReload,
                      subtitle: l10n.hardReloadHint,
                      icon: Icons.refresh,
                      onTap: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(l10n.hardReloadTitle),
                            content: Text(l10n.hardReloadBody),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text(l10n.cancel),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text(l10n.hardReloadConfirm),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) await hardReloadApp();
                      },
                    ),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }
}

/// Language: system (default) | Traditional Chinese | English.
class _LanguageSettingsPanel extends ConsumerWidget {
  const _LanguageSettingsPanel();

  static const _modes = ['system', 'zh', 'en'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final store = ref.watch(goalSettingsStoreProvider);
    ref.watch(themeTickProvider);
    final current = store.appLocaleMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.languageSubtitle,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final mode in _modes)
              ChoiceChip(
                label: Text(localeModeLabel(l10n, mode)),
                selected: current == mode,
                onSelected: (_) async {
                  await store.setAppLocaleMode(mode);
                  ref.read(themeTickProvider.notifier).state++;
                },
                selectedColor: AppColors.accent.withValues(alpha: 0.22),
                labelStyle: TextStyle(
                  fontWeight:
                      current == mode ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.inkPrimary,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MultiGoalSettings extends ConsumerWidget {
  const _MultiGoalSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final store = ref.watch(goalSettingsStoreProvider);
    ref.watch(dailyGoalTickProvider);
    void tick() => ref.read(dailyGoalTickProvider.notifier).state++;

    return Column(
      children: [
        _GoalStepperTile(
          icon: Icons.today,
          title: l10n.goalToday,
          value: store.goalUnits,
          onChanged: (v) async {
            await store.setGoalUnits(v);
            tick();
          },
        ),
        const SizedBox(height: 8),
        _GoalStepperTile(
          icon: Icons.date_range,
          title: l10n.goalRolling(store.rollingDays),
          value: store.rollingTarget,
          enabled: store.rollingEnabled,
          onToggle: (v) async {
            await store.setRollingEnabled(v);
            tick();
          },
          onChanged: (v) async {
            await store.setRollingTarget(v);
            tick();
          },
          extra: Row(
            children: [
              Text(l10n.daysLabel, style: const TextStyle(fontSize: 12)),
              IconButton(
                icon: const Icon(Icons.remove, size: 18),
                onPressed: store.rollingDays <= 2
                    ? null
                    : () async {
                        await store.setRollingDays(store.rollingDays - 1);
                        tick();
                      },
              ),
              Text('${store.rollingDays}'),
              IconButton(
                icon: const Icon(Icons.add, size: 18),
                onPressed: store.rollingDays >= 31
                    ? null
                    : () async {
                        await store.setRollingDays(store.rollingDays + 1);
                        tick();
                      },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _GoalStepperTile(
          icon: Icons.calendar_month,
          title: l10n.goalMonth,
          value: store.monthTarget,
          enabled: store.monthEnabled,
          onToggle: (v) async {
            await store.setMonthEnabled(v);
            tick();
          },
          onChanged: (v) async {
            await store.setMonthTarget(v);
            tick();
          },
        ),
        const SizedBox(height: 8),
        _GoalStepperTile(
          icon: Icons.calendar_today,
          title: l10n.goalYear,
          value: store.yearTarget,
          enabled: store.yearEnabled,
          onToggle: (v) async {
            await store.setYearEnabled(v);
            tick();
          },
          onChanged: (v) async {
            await store.setYearTarget(v);
            tick();
          },
        ),
      ],
    );
  }
}

class _GoalStepperTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final int value;
  final ValueChanged<int> onChanged;
  final bool? enabled;
  final ValueChanged<bool>? onToggle;
  final Widget? extra;

  const _GoalStepperTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.enabled,
    this.onToggle,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final on = enabled ?? true;
    return Material(
      color: AppColors.paperElevated,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.accent, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(title)),
                if (onToggle != null) Switch(value: on, onChanged: onToggle),
                IconButton(
                  onPressed: !on || value <= 1
                      ? null
                      : () => onChanged(value - 1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: !on ? null : () => onChanged(value + 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            if (extra != null && on) extra!,
          ],
        ),
      ),
    );
  }
}

class _SearchT2sSetting extends ConsumerWidget {
  const _SearchT2sSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final store = ref.watch(goalSettingsStoreProvider);
    ref.watch(dailyGoalTickProvider);
    final on = store.searchTradToSimp;
    return Material(
      color: AppColors.paperElevated,
      borderRadius: BorderRadius.circular(12),
      child: SwitchListTile(
        secondary: Icon(Icons.translate, color: AppColors.manga),
        title: Text(l10n.searchT2s),
        subtitle: Text(
          l10n.searchT2sHint,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        value: on,
        onChanged: (v) async {
          await store.setSearchTradToSimp(v);
          ref.read(dailyGoalTickProvider.notifier).state++;
        },
      ),
    );
  }
}

class _TitleS2tSetting extends ConsumerWidget {
  const _TitleS2tSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final store = ref.watch(goalSettingsStoreProvider);
    ref.watch(dailyGoalTickProvider);
    final on = store.titleSimpToTrad;
    return Material(
      color: AppColors.paperElevated,
      borderRadius: BorderRadius.circular(12),
      child: SwitchListTile(
        secondary: Icon(Icons.title, color: AppColors.lightNovel),
        title: Text(l10n.titleS2t),
        subtitle: Text(
          l10n.titleS2tHint,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        value: on,
        onChanged: (v) async {
          await store.setTitleSimpToTrad(v);
          ref.read(dailyGoalTickProvider.notifier).state++;
        },
      ),
    );
  }
}

class _ThemeSettingsPanel extends ConsumerWidget {
  const _ThemeSettingsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final store = ref.watch(goalSettingsStoreProvider);
    ref.watch(themeTickProvider);
    final isSystem = store.themeMode == 'system';
    final showing = AppColors.currentPack;
    final lightId = store.themeLightPackId;
    final darkId = store.themeDarkPackId;
    final manualId = store.themePackId;

    void bump() => ref.read(themeTickProvider.notifier).state++;

    String labelOf(String id) => themePackLabel(l10n, id);

    Future<void> setSystem(bool on) async {
      await store.setThemeMode(on ? 'system' : 'manual');
      if (!on) {
        // Keep current pack when leaving system mode (no sudden jump).
        await store.setThemePackId(showing.id);
      }
      bump();
    }

    Future<void> pickPack(AppThemePack pack) async {
      if (pack.isDark) {
        await store.setThemeDarkPackId(pack.id);
      } else {
        await store.setThemeLightPackId(pack.id);
      }
      if (!isSystem) await store.setThemePackId(pack.id);
      bump();
    }

    return Material(
      color: AppColors.paperElevated,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.brightness_auto, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            l10n.themeFollowSystem,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isSystem
                            ? l10n.themeSystemDetail(
                                labelOf(lightId),
                                labelOf(darkId),
                              )
                            : l10n.themeManualHint,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(value: isSystem, onChanged: setSystem),
              ],
            ),
            if (isSystem) ...[
              const SizedBox(height: 14),
              _PackGroup(
                title: l10n.themeDayPacks,
                packs: AppThemePacks.all.where((p) => !p.isDark).toList(),
                selectedId: lightId,
                showingId: showing.id,
                onPick: pickPack,
              ),
              const SizedBox(height: 14),
              _PackGroup(
                title: l10n.themeNightPacks,
                packs: AppThemePacks.all.where((p) => p.isDark).toList(),
                selectedId: darkId,
                showingId: showing.id,
                onPick: pickPack,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.themeShowingNow(themePackLabel(l10n, showing.id)),
                style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
              ),
            ] else ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final pack in AppThemePacks.all)
                    _ThemePackCard(
                      pack: pack,
                      selected: pack.id == manualId,
                      showing: pack.id == showing.id,
                      onTap: () => pickPack(pack),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PackGroup extends StatelessWidget {
  final String title;
  final List<AppThemePack> packs;
  final String selectedId;
  final String showingId;
  final void Function(AppThemePack) onPick;

  const _PackGroup({
    required this.title,
    required this.packs,
    required this.selectedId,
    required this.showingId,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.inkSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final pack in packs)
              _ThemePackCard(
                pack: pack,
                selected: pack.id == selectedId,
                showing: pack.id == showingId,
                onTap: () => onPick(pack),
              ),
          ],
        ),
      ],
    );
  }
}

class _ThemePackCard extends StatelessWidget {
  final AppThemePack pack;
  final bool selected;
  final bool showing;
  final VoidCallback onTap;

  const _ThemePackCard({
    required this.pack,
    required this.selected,
    required this.showing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = pack.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 116,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? p.accent : p.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mini preview: surface card + accent bar + two ink lines.
            Container(
              height: 56,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 10,
                    width: 44,
                    decoration: BoxDecoration(
                      color: p.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 5,
                    width: 70,
                    decoration: BoxDecoration(
                      color: p.inkPrimary.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 5,
                    width: 52,
                    decoration: BoxDecoration(
                      color: p.inkMuted,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    themePackLabel(AppLocalizations.of(context), pack.id),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: p.inkPrimary,
                    ),
                  ),
                ),
                if (showing)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(Icons.visibility, size: 13, color: p.accent),
                  ),
                Icon(
                  pack.isDark ? Icons.dark_mode : Icons.light_mode,
                  size: 14,
                  color: p.inkMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeDensitySetting extends ConsumerWidget {
  const _HomeDensitySetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final store = ref.watch(goalSettingsStoreProvider);
    ref.watch(dailyGoalTickProvider);
    final density = store.homeGridDensity;

    return Material(
      color: AppColors.paperElevated,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.grid_view, color: AppColors.manga, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.posterSize,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'large', label: Text(l10n.densityGallery)),
                ButtonSegment(
                  value: 'comfortable',
                  label: Text(l10n.densityStandard),
                ),
                ButtonSegment(
                  value: 'compact',
                  label: Text(l10n.densityCompact),
                ),
              ],
              selected: {density},
              onSelectionChanged: (s) async {
                await store.setHomeGridDensity(s.first);
                ref.read(dailyGoalTickProvider.notifier).state++;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.crop_free, color: AppColors.manga, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.posterCrop,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'cover', label: Text(l10n.fitCover)),
                ButtonSegment(value: 'contain', label: Text(l10n.fitContain)),
              ],
              selected: {store.posterImageFit},
              onSelectionChanged: (s) async {
                await store.setPosterImageFit(s.first);
                ref.read(dailyGoalTickProvider.notifier).state++;
              },
            ),
            const SizedBox(height: 6),
            Text(
              l10n.posterFitHint,
              style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.image_outlined, color: AppColors.accent, size: 20),
                const SizedBox(width: 8),
                Text(
                  l10n.homeHeroSetting,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'daily',
                  label: Text(l10n.heroModeDaily),
                ),
                ButtonSegment(
                  value: 'pinned',
                  label: Text(l10n.heroModePinned),
                ),
                ButtonSegment(value: 'off', label: Text(l10n.heroModeOff)),
              ],
              selected: {store.homeHeroMode},
              onSelectionChanged: (s) async {
                await store.setHomeHeroMode(s.first);
                ref.read(dailyGoalTickProvider.notifier).state++;
              },
            ),
            const SizedBox(height: 6),
            Text(
              l10n.heroModeHint,
              style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(Icons.sports_esports, color: AppColors.accent),
              title: Text(l10n.funMode),
              subtitle: Text(l10n.funModeHint),
              value: store.funMode,
              onChanged: (v) async {
                await store.setFunMode(v);
                ref.read(dailyGoalTickProvider.notifier).state++;
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                Icons.auto_awesome,
                color: store.funMode ? AppColors.accent : AppColors.inkMuted,
              ),
              title: Text(l10n.funParticles),
              subtitle: Text(
                store.funMode ? l10n.funParticlesOn : l10n.funParticlesNeedFun,
              ),
              value: store.funMode && store.funParticles,
              onChanged: store.funMode
                  ? (v) async {
                      await store.setFunParticles(v);
                      ref.read(dailyGoalTickProvider.notifier).state++;
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationSettingsPanel extends ConsumerWidget {
  const _NotificationSettingsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cache = ref.watch(notificationSettingsProvider);
    final goals = ref.watch(goalSettingsStoreProvider);
    ref.watch(dailyGoalTickProvider);
    final master = cache.notificationsEnabled;
    final deadline = cache.getNotificationEnabled(
      ReminderTypes.settingDeadline,
    );
    final stale = cache.getNotificationEnabled(ReminderTypes.settingStale);
    final daily = cache.getNotificationEnabled(ReminderTypes.settingDailyGoal);
    final staleDays = cache.staleDays;
    final offsets = goals.deadlineReminderDays.toSet();
    final overdue = goals.deadlineRemindOverdue;
    final browserPerm = kIsWeb ? WebBrowserNotification.permission : null;

    void tick() {
      ref.read(notificationsTickProvider.notifier).state++;
      ref.read(dailyGoalTickProvider.notifier).state++;
    }

    return Column(
      children: [
        _SwitchTile(
          title: l10n.notifMaster,
          subtitle: l10n.notifMasterHint,
          icon: Icons.notifications_outlined,
          value: master,
          onChanged: (v) async {
            await cache.setNotificationsEnabled(v);
            tick();
          },
        ),
        const SizedBox(height: 8),
        _SwitchTile(
          title: l10n.notifDeadline,
          subtitle: l10n.notifDeadlineHint,
          icon: Icons.alarm_outlined,
          value: deadline,
          onChanged: master
              ? (v) async {
                  await cache.setNotificationEnabled(
                    ReminderTypes.settingDeadline,
                    v,
                  );
                  tick();
                }
              : null,
        ),
        if (deadline && master) ...[
          const SizedBox(height: 4),
          Material(
            color: AppColors.paperElevated,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.notifOffsetLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final d in [14, 7, 5, 3, 2, 1, 0])
                        FilterChip(
                          label: Text(
                            d == 0 ? l10n.notifDayZero : l10n.notifDaysN(d),
                          ),
                          selected: offsets.contains(d),
                          onSelected: (on) async {
                            final next = Set<int>.from(offsets);
                            if (on) {
                              next.add(d);
                            } else {
                              next.remove(d);
                            }
                            if (next.isEmpty) next.add(0);
                            await goals.setDeadlineReminderDays(next.toList());
                            tick();
                          },
                        ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.notifOverdueAlso,
                      style: const TextStyle(fontSize: 13),
                    ),
                    value: overdue,
                    onChanged: (v) async {
                      await goals.setDeadlineRemindOverdue(v);
                      tick();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        _SwitchTile(
          title: l10n.notifStale,
          subtitle: l10n.notifStaleHint(staleDays),
          icon: Icons.hourglass_bottom_outlined,
          value: stale,
          onChanged: master
              ? (v) async {
                  await cache.setNotificationEnabled(
                    ReminderTypes.settingStale,
                    v,
                  );
                  tick();
                }
              : null,
        ),
        if (stale && master) ...[
          const SizedBox(height: 4),
          Material(
            color: AppColors.paperElevated,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.notifStaleDays,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  IconButton(
                    onPressed: staleDays <= 1
                        ? null
                        : () async {
                            await cache.setStaleDays(staleDays - 1);
                            tick();
                          },
                    icon: const Icon(Icons.remove_circle_outline, size: 20),
                  ),
                  Text(
                    '$staleDays',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: staleDays >= 30
                        ? null
                        : () async {
                            await cache.setStaleDays(staleDays + 1);
                            tick();
                          },
                    icon: const Icon(Icons.add_circle_outline, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        _SwitchTile(
          title: l10n.notifDailyGoal,
          subtitle: l10n.notifDailyGoalHint,
          icon: Icons.flag_outlined,
          value: daily,
          onChanged: master
              ? (v) async {
                  await cache.setNotificationEnabled(
                    ReminderTypes.settingDailyGoal,
                    v,
                  );
                  tick();
                }
              : null,
        ),
        if (kIsWeb) ...[
          const SizedBox(height: 8),
          Material(
            color: AppColors.paperElevated,
            borderRadius: BorderRadius.circular(12),
            child: ListTile(
              leading: Icon(Icons.web, color: AppColors.manga),
              title: Text(l10n.browserNotifications),
              subtitle: Text(
                _browserPermLabel(l10n, browserPerm),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              trailing: browserPerm == 'granted'
                  ? Icon(Icons.check_circle, color: AppColors.success)
                  : TextButton(
                      onPressed: () async {
                        final r =
                            await WebBrowserNotification.requestPermission();
                        tick();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.browserPermResult(r)),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Text(l10n.browserAllow),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: Text(
              l10n.browserNotifHint,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Material(
          color: AppColors.paperElevated,
          borderRadius: BorderRadius.circular(12),
          child: ListTile(
            leading: Icon(Icons.refresh, color: AppColors.lightNovel),
            title: Text(l10n.runReminderCheck),
            subtitle: Text(
              l10n.runReminderCheckHint,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            onTap: () async {
              final n = await ref
                  .read(notificationsNotifierProvider.notifier)
                  .runCheck();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    n == 0 ? l10n.noNewReminders : l10n.newRemindersCount(n),
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _browserPermLabel(AppLocalizations l10n, String? p) {
    switch (p) {
      case 'granted':
        return l10n.browserPermGranted;
      case 'denied':
        return l10n.browserPermDenied;
      case 'default':
        return l10n.browserPermDefault;
      default:
        return p ?? l10n.browserPermUnsupported;
    }
  }
}

class _SwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paperElevated,
      borderRadius: BorderRadius.circular(12),
      child: SwitchListTile(
        secondary: Icon(icon, color: AppColors.manga),
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _SettingTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paperElevated,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        leading: Icon(icon, color: AppColors.manga),
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        trailing: Icon(Icons.chevron_right, color: AppColors.textMuted),
        onTap: onTap,
      ),
    );
  }
}
