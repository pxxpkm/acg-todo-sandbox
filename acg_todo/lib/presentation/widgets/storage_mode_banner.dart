import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_typography.dart';
import 'package:acg_todo/core/utils/web_hard_reload.dart';
import 'package:acg_todo/data/local/library_backend_info.dart';
import 'package:acg_todo/data/local/server_health.dart';
import 'package:acg_todo/l10n/app_localizations.dart';

/// Shown on Web when not connected to local SQLite API (Hive mode).
///
/// - **Localhost**: nudge toward `proxy_server.py` + 8080 disk library.
/// - **Deployed host** (Cloudflare etc.): hive + backup discipline; no 8080 nag.
class StorageModeBanner extends ConsumerStatefulWidget {
  const StorageModeBanner({super.key});

  @override
  ConsumerState<StorageModeBanner> createState() => _StorageModeBannerState();
}

class _StorageModeBannerState extends ConsumerState<StorageModeBanner> {
  bool _dismissed = false;
  bool _retrying = false;

  bool get _isLocalDevHost {
    final h = Uri.base.host.toLowerCase();
    return h.isEmpty ||
        h == 'localhost' ||
        h == '127.0.0.1' ||
        h == '0.0.0.0' ||
        h.endsWith('.local');
  }

  Future<void> _retryProbe() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    final health = await probeLibraryServer();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _retrying = false);
    if (health != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.reloadingDisk),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1200),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await hardReloadApp();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isLocalDevHost ? l10n.healthFailLocal : l10n.healthFailCloud,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showHelp() {
    final local = _isLocalDevHost;
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(local ? l10n.localDiskTitle : l10n.cloudBrowserTitle),
        content: Text(local ? l10n.localDiskHelp : l10n.cloudBrowserHelp),
        actions: [
          if (!local)
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/settings');
              },
              child: Text(l10n.goBackupSettings),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.gotIt),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);

    // Sandbox port: always show so we never confuse with formal :8080.
    final port = Uri.base.hasPort ? Uri.base.port : 0;
    if (port == 8090) {
      return Material(
        color: AppColors.accent.withValues(alpha: 0.18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              const Icon(Icons.science_outlined, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.sandboxPortHint,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_dismissed) return const SizedBox.shrink();
    final info = ref.watch(libraryBackendInfoProvider);
    if (info.isServer) return const SizedBox.shrink();

    final local = _isLocalDevHost;

    return Material(
      color: AppColors.warning.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.info_outline,
                size: 18,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    local ? l10n.notConnectedDisk : l10n.browserDataRisk,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 0,
                    children: [
                      if (local)
                        TextButton(
                          onPressed: _retrying ? null : _retryProbe,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            foregroundColor: AppColors.accent,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: _retrying
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n.retryConnect),
                        )
                      else
                        TextButton(
                          onPressed: () => context.push('/settings'),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            foregroundColor: AppColors.accent,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(l10n.exportBackup),
                        ),
                      TextButton(
                        onPressed: _showHelp,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          foregroundColor: AppColors.inkSecondary,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Text(l10n.help),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => setState(() => _dismissed = true),
            ),
          ],
        ),
      ),
    );
  }
}
