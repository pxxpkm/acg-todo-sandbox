import 'package:flutter/material.dart' hide DateUtils;

import 'package:acg_todo/core/l10n/locale_settings.dart';
import 'package:acg_todo/core/theme/app_colors.dart';
import 'package:acg_todo/core/theme/app_shadows.dart';
import 'package:acg_todo/core/utils/date_utils.dart';
import 'package:acg_todo/l10n/app_localizations.dart';

class DeadlineBadge extends StatelessWidget {
  final DateTime deadline;

  const DeadlineBadge({super.key, required this.deadline});

  @override
  Widget build(BuildContext context) {
    final days = DateUtils.daysUntil(deadline);
    final color = _colorForDays(days);
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.paperElevated.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.55)),
        boxShadow: AppShadows.soft,
      ),
      child: Text(
        formatCountdownL10n(l10n, deadline),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Color _colorForDays(int days) {
    if (days < 0) return AppColors.danger;
    if (days <= 1) return AppColors.warning;
    if (days <= 3) return AppColors.warning;
    return AppColors.success;
  }
}
