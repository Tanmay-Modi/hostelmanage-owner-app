import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'pressable.dart';

/// `card` bg, radius 24, sh1 — the universal soft-shadow container (spec
/// section 4). Optionally pressable (scale 0.975) when [onTap] is given.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.color,
    this.radius = AppRadius.lg,
    this.shadow,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? context.colors.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ?? context.shadows.card,
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Pressable(onTap: onTap, scale: 0.975, borderRadius: BorderRadius.circular(radius), child: content);
  }
}
