import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A single "stat at a glance" card — big value, small label, optional icon.
/// Used by the Dashboard's stats strip and the Reports summary grid.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.icon, this.valueColor});

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: valueColor ?? AppColors.primary),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              value,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: valueColor ?? AppColors.primary),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
