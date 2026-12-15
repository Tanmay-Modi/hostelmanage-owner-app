import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'pressable.dart';

enum AppButtonVariant { primary, dark, soft, ghost, danger, dangerSolid, success, plain }

enum AppButtonSize { lg, md, sm }

/// Pill button with the spec's 8 color variants (section 4) — replaces
/// `ElevatedButton`/`OutlinedButton`/`TextButton` in rebuilt screens. Press
/// feedback is `Pressable`'s scale (0.97), never a ripple.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.lg,
    this.icon,
    this.loading = false,
    this.block = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? icon;
  final bool loading;
  final bool block;

  double get _height => switch (size) { AppButtonSize.lg => 54, AppButtonSize.md => 48, AppButtonSize.sm => 40 };
  double get _fontSize => switch (size) { AppButtonSize.lg => 16, AppButtonSize.md => 15, AppButtonSize.sm => 14 };
  EdgeInsets get _padding => switch (size) {
        AppButtonSize.sm => const EdgeInsets.symmetric(horizontal: 16),
        _ => const EdgeInsets.symmetric(horizontal: 22),
      };

  (Color bg, Color fg, List<BoxShadow>?) _colors(BuildContext context) {
    final c = context.colors;
    return switch (variant) {
      AppButtonVariant.primary => (c.primaryBtn, Colors.white, AppShadows.primaryGlow),
      AppButtonVariant.dark => (c.navy, c.background, null),
      AppButtonVariant.soft => (c.primarySoft, c.primary, null),
      AppButtonVariant.ghost => (c.surface, c.textPrimary, context.shadows.card),
      AppButtonVariant.danger => (c.dangerSoft, c.danger, null),
      AppButtonVariant.dangerSolid => (AppFixedColors.dangerSolid, Colors.white, null),
      AppButtonVariant.success => (AppFixedColors.successSolid, Colors.white, null),
      AppButtonVariant.plain => (Colors.transparent, c.textSecondary, null),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg, shadow) = _colors(context);
    final disabled = onPressed == null && !loading;

    Widget content = Row(
      mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation(fg.withValues(alpha: 0.9)),
              backgroundColor: fg.withValues(alpha: 0.35),
            ),
          )
        else if (icon != null)
          IconTheme(data: IconThemeData(color: fg, size: 18), child: icon!),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: fg, fontSize: _fontSize, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );

    content = Container(
      height: _height,
      padding: _padding,
      width: block ? double.infinity : null,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: shadow,
      ),
      child: content,
    );

    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: Pressable(onTap: disabled ? null : onPressed, scale: 0.97, child: content),
    );
  }
}

/// Equal-flex row of buttons, gap 10 — spec's `ButtonRow`.
class AppButtonRow extends StatelessWidget {
  const AppButtonRow({super.key, required this.children, this.gap = 10});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) items.add(SizedBox(width: gap));
      items.add(Expanded(child: children[i]));
    }
    return Row(children: items);
  }
}
