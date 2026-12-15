import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Card-based list row — used in place of a bare `ListTile` for anything
/// with status/metadata (tenants, payments, requests), for a little more
/// visual structure than a plain divided list at near-zero extra cost.
class AppListCard extends StatelessWidget {
  const AppListCard({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.leading,
    this.highlighted = false,
    this.titleStyle,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leading;
  final VoidCallback? onTap;

  /// Tints the card with a faint primary wash — used for "unread"/"new" rows.
  final bool highlighted;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: highlighted ? colors.primarySoft : colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: context.shadows.card,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.md)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: titleStyle ?? const TextStyle(fontWeight: FontWeight.w700)),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(subtitle!, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[const SizedBox(width: AppSpacing.sm), trailing!],
                  if (onTap != null && trailing == null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Icon(Icons.chevron_right, color: colors.textSecondary, size: 20),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tinted circular icon used as `AppListCard.leading` — consistent module
/// avatar instead of a bare `Icon` floating in the row.
class AppListIcon extends StatelessWidget {
  const AppListIcon({super.key, required this.icon, this.color});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? context.colors.primary;
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(color: resolved.withValues(alpha: 0.12), shape: BoxShape.circle),
      child: Icon(icon, color: resolved, size: 20),
    );
  }
}
