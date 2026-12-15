import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'icon_tile.dart';

/// A single "stat at a glance" card — icon chip, big tabular-nums value,
/// small muted label, optional tap-through chevron. Used by the Dashboard's
/// occupancy/vacancy tiles, "needs attention" alerts, the Operations hub
/// counts, and the Reports summary grid.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.tileColor = TileColor.indigo,
    this.valueColor,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final TileColor tileColor;

  /// Overrides the value text color (and the icon chip's tint) — used for a
  /// "needs attention" tile that should always read as a warning/danger
  /// regardless of [tileColor].
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: context.shadows.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (icon != null)
                      valueColor != null
                          ? IconTile.custom(icon: icon!, color: valueColor!, size: 36)
                          : IconTile(icon: icon!, tileColor: tileColor, size: 36),
                    if (onTap != null) Icon(Icons.chevron_right, color: colors.textTertiary, size: 20),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  value,
                  style: kTabularNums.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: valueColor ?? colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(label, style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
