import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:acg_todo/core/constants.dart';
import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_typography.dart';
import 'package:acg_todo/l10n/app_localizations.dart';

/// Shell destinations (index must match StatefulShellBranch order).
class ShellDest {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String path;

  const ShellDest({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.path,
  });
}

List<ShellDest> shellDestinations(AppLocalizations l10n) => [
  ShellDest(
    label: l10n.navHome,
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    path: '/',
  ),
  ShellDest(
    label: l10n.navLibrary,
    icon: Icons.grid_view_outlined,
    selectedIcon: Icons.grid_view,
    path: '/library',
  ),
  ShellDest(
    label: l10n.navCollection,
    icon: Icons.folder_outlined,
    selectedIcon: Icons.folder,
    path: '/collection',
  ),
  ShellDest(
    label: l10n.navSettings,
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    path: '/settings',
  ),
];

const kShellWideBreakpoint = 800.0;

/// Wide: fixed [NavigationRail]. Narrow: [Drawer] (open via menu).
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  void _go(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dests = shellDestinations(l10n);
    final wide = MediaQuery.sizeOf(context).width >= kShellWideBreakpoint;
    final index = navigationShell.currentIndex;
    final title = dests[index.clamp(0, dests.length - 1)].label;

    return Scaffold(
      backgroundColor: AppColors.paperBg,
      drawer: wide
          ? null
          : _ShellDrawer(
              destinations: dests,
              selectedIndex: index,
              onSelect: (i) {
                Navigator.of(context).pop();
                _go(i);
              },
            ),
      body: Row(
        children: [
          if (wide)
            _ShellRail(
              destinations: dests,
              selectedIndex: index,
              onSelect: _go,
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!wide)
                  Material(
                    color: AppColors.paperElevated,
                    child: SafeArea(
                      bottom: false,
                      child: SizedBox(
                        height: 52,
                        child: Row(
                          children: [
                            Builder(
                              builder: (ctx) => IconButton(
                                icon: const Icon(Icons.menu),
                                color: AppColors.inkSecondary,
                                onPressed: () => Scaffold.of(ctx).openDrawer(),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                title,
                                style: AppTypography.title.copyWith(
                                  fontSize: 17,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (!wide) Divider(height: 1, color: AppColors.borderSubtle),
                Expanded(child: navigationShell),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShellRail extends StatelessWidget {
  final List<ShellDest> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _ShellRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final extended = MediaQuery.sizeOf(context).width >= 1100;
    return Material(
      color: AppColors.paperElevated,
      child: SafeArea(
        right: false,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            NavigationRail(
              extended: extended,
              minExtendedWidth: 168,
              backgroundColor: AppColors.paperElevated,
              indicatorColor: AppColors.accent.withValues(alpha: 0.16),
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelect,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              selectedIconTheme: IconThemeData(color: AppColors.accent),
              unselectedIconTheme: IconThemeData(color: AppColors.inkSecondary),
              selectedLabelTextStyle: AppTypography.caption.copyWith(
                color: AppColors.inkPrimary,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelTextStyle: AppTypography.caption.copyWith(
                color: AppColors.inkSecondary,
              ),
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.borderSubtle,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShellDrawer extends StatelessWidget {
  final List<ShellDest> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _ShellDrawer({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Drawer(
      backgroundColor: AppColors.paperElevated,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text(
                l10n.appTitle,
                style: AppTypography.title.copyWith(fontSize: 18),
              ),
            ),
            Divider(height: 1, color: AppColors.borderSubtle),
            const SizedBox(height: 8),
            for (var i = 0; i < destinations.length; i++)
              ListTile(
                leading: Icon(
                  selectedIndex == i
                      ? destinations[i].selectedIcon
                      : destinations[i].icon,
                  color: selectedIndex == i
                      ? AppColors.accent
                      : AppColors.inkSecondary,
                ),
                title: Text(
                  destinations[i].label,
                  style: AppTypography.body.copyWith(
                    fontWeight: selectedIndex == i
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: AppColors.inkPrimary,
                  ),
                ),
                selected: selectedIndex == i,
                selectedTileColor: AppColors.accent.withValues(alpha: 0.12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onTap: () => onSelect(i),
              ),
            const Spacer(),
            Divider(height: 1, color: AppColors.borderSubtle),
            ListTile(
              leading: Icon(Icons.code_outlined, color: AppColors.inkSecondary),
              title: Text(
                l10n.openSourceLinkLabel,
                style: AppTypography.caption.copyWith(
                  color: AppColors.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'github.com/pxxpkm/acg-todo-sandbox',
                style: AppTypography.micro.copyWith(color: AppColors.inkMuted),
              ),
              onTap: () async {
                final uri = Uri.parse(kGithubRepoUrl);
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
