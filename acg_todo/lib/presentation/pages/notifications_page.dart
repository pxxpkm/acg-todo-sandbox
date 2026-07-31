import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_scaffold.dart';
import 'package:acg_todo/domain/entities/item.dart';
import 'package:acg_todo/domain/entities/notification.dart';
import 'package:acg_todo/domain/services/reminder_types.dart';
import 'package:acg_todo/l10n/app_localizations.dart';
import 'package:acg_todo/presentation/providers/items_provider.dart';
import 'package:acg_todo/presentation/providers/notification_providers.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationsNotifierProvider.notifier).markAllSeen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final notifications = ref.watch(notificationsNotifierProvider);
    final items = ref.watch(itemsNotifierProvider);
    final itemMap = {for (final i in items) i.id: i};

    final grouped = <String, List<AppNotification>>{};
    for (final n in notifications) {
      grouped.putIfAbsent(n.type, () => []).add(n);
    }

    return AppScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Text(
                      l10n.notificationsCenter,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (notifications.isNotEmpty)
                    TextButton(
                      onPressed: () => ref
                          .read(notificationsNotifierProvider.notifier)
                          .clearAll(),
                      child: Text(l10n.clearAll),
                    ),
                ],
              ),
            ),
            Expanded(
              child: notifications.isEmpty
                  ? _emptyState(l10n)
                  : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _maybeSection(
                          l10n.filterDailyGoal,
                          grouped[ReminderTypes.dailyGoal],
                          Icons.flag_outlined,
                          AppColors.accent,
                          itemMap,
                          l10n,
                        ),
                        ..._deadlineSections(grouped, itemMap, l10n),
                        _maybeSection(
                          l10n.filterOverdue,
                          grouped[ReminderTypes.overdue],
                          Icons.warning_amber,
                          AppColors.danger,
                          itemMap,
                          l10n,
                        ),
                        _maybeSection(
                          l10n.filterStale,
                          grouped[ReminderTypes.stale],
                          Icons.hourglass_disabled,
                          AppColors.textSecondary,
                          itemMap,
                          l10n,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _deadlineSections(
    Map<String, List<AppNotification>> grouped,
    Map<String, Item> itemMap,
    AppLocalizations l10n,
  ) {
    final keys =
        grouped.keys
            .where((k) => ReminderTypes.parseDeadlineDays(k) != null)
            .toList()
          ..sort((a, b) {
            final da = ReminderTypes.parseDeadlineDays(a)!;
            final db = ReminderTypes.parseDeadlineDays(b)!;
            return da.compareTo(db);
          });
    return [
      for (final k in keys)
        _maybeSection(
          _deadlineSectionTitle(k, l10n),
          grouped[k],
          Icons.access_time,
          AppColors.warning,
          itemMap,
          l10n,
        ),
    ];
  }

  String _deadlineSectionTitle(String type, AppLocalizations l10n) {
    final n = ReminderTypes.parseDeadlineDays(type);
    if (n == null) return type;
    if (n == 0) return l10n.dueToday;
    if (n == 1) return l10n.dueTomorrow;
    return l10n.dueInNDays(n);
  }

  Widget _maybeSection(
    String title,
    List<AppNotification>? list,
    IconData icon,
    Color color,
    Map<String, Item> itemMap,
    AppLocalizations l10n,
  ) {
    if (list == null || list.isEmpty) return const SizedBox.shrink();
    return _section(title, list, icon, color, itemMap, l10n);
  }

  Widget _section(
    String title,
    List<AppNotification> list,
    IconData icon,
    Color color,
    Map<String, Item> itemMap,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        for (final n in list) _tile(n, itemMap, color, l10n),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _tile(
    AppNotification n,
    Map<String, Item> itemMap,
    Color color,
    AppLocalizations l10n,
  ) {
    final isDaily = n.type == ReminderTypes.dailyGoal;
    final item = itemMap[n.itemId];
    final title = isDaily ? l10n.dailyGoalIncomplete : (item?.title ?? n.itemId);
    final subtitle = _subtitleFor(n.type, l10n);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.paperElevated,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            subtitle,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          trailing: isDaily || item == null
              ? Icon(Icons.chevron_right, color: AppColors.textMuted)
              : IconButton(
                  tooltip: '+1',
                  icon: Icon(Icons.add_circle, color: color),
                  onPressed: () async {
                    await ref
                        .read(itemsNotifierProvider.notifier)
                        .incrementProgress(item.id);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${item.title} +1'),
                        duration: const Duration(milliseconds: 800),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
          onTap: () {
            if (isDaily) {
              context.pop();
            } else if (item != null) {
              context.push('/item/${item.id}');
            }
          },
        ),
      ),
    );
  }

  String _subtitleFor(String type, AppLocalizations l10n) {
    if (type == ReminderTypes.overdue) return l10n.overdueLabel;
    if (type == ReminderTypes.stale) return l10n.staleMessage;
    if (type == ReminderTypes.dailyGoal) return l10n.dailyGoalNotMet;
    final n = ReminderTypes.parseDeadlineDays(type);
    if (n != null) {
      if (n == 0) return l10n.dueToday;
      if (n == 1) return l10n.dueTomorrow;
      return l10n.dueInNDays(n);
    }
    // legacy types
    if (type == 'deadline_3day') return l10n.dueInNDays(3);
    if (type == 'deadline_1day') return l10n.dueTomorrow;
    if (type == 'deadline_today') return l10n.dueToday;
    return type;
  }

  Widget _emptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notifications_none, size: 64, color: AppColors.inkMuted),
          const SizedBox(height: 12),
          Text(l10n.noNotifications, style: TextStyle(color: AppColors.inkMuted)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () async {
              final n = await ref
                  .read(notificationsNotifierProvider.notifier)
                  .runCheck();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    n == 0 ? l10n.noNewReminders : l10n.newRemindersCount(n),
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Text(l10n.checkNow),
          ),
        ],
      ),
    );
  }
}
