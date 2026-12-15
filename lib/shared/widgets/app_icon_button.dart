import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'count_badge.dart';
import 'pressable.dart';

/// 44px circular icon button (spec section 4). Plain variant presses to a
/// `sunken` flash; `filled` adds a `card` background + sh1 so it reads on
/// top of a photo/gradient background (e.g. Home's search/bell buttons).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.filled = false,
    this.badgeCount = 0,
    this.semanticLabel,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final bool filled;
  final int badgeCount;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget button = Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? colors.surface : Colors.transparent,
        shape: BoxShape.circle,
        boxShadow: filled ? context.shadows.card : null,
      ),
      child: IconTheme(data: IconThemeData(color: colors.textPrimary, size: 20), child: icon),
    );

    if (badgeCount > 0) {
      button = Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          Positioned(top: 2, right: 2, child: CountBadge(count: badgeCount, borderColor: filled ? colors.surface : colors.background)),
        ],
      );
    }

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Pressable(
        onTap: onPressed,
        scale: 0.92,
        pressedColor: filled ? null : colors.sunken,
        borderRadius: BorderRadius.circular(22),
        child: button,
      ),
    );
  }
}
