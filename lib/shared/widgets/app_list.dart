import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'pressable.dart';

/// One card (radius 24, sh1, clipped) containing a column of `AppListRow`s
/// with hairline separators between them — spec section 4's `AppList`.
class AppList extends StatelessWidget {
  const AppList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: context.shadows.card,
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// A single row inside an `AppList`. Pad 12x14, minHeight 60 (52 if
/// [compact]), gap 12 between leading/title-block/trailing. The hairline
/// separator below the row starts at x=66 when [leading] is present (so it
/// clears an avatar/tile), or x=14 for "plain" rows with no leading element
/// — pass [showSeparator]=false on a list's last row.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.showChevron = false,
    this.onTap,
    this.compact = false,
    this.alignTop = false,
    this.showSeparator = true,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool showChevron;
  final VoidCallback? onTap;
  final bool compact;
  final bool alignTop;
  final bool showSeparator;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final row = Container(
      constraints: BoxConstraints(minHeight: compact ? 52 : 60),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.3, color: colors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(subtitle!, style: TextStyle(fontSize: 13, height: 1.35, color: colors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          if (showChevron) ...[
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, size: 18, color: colors.textTertiary),
          ],
        ],
      ),
    );

    final inset = leading != null ? 66.0 : 14.0;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row,
        if (showSeparator) Padding(padding: EdgeInsets.only(left: inset), child: Container(height: 1, color: colors.hairline)),
      ],
    );

    if (onTap == null) return content;
    return Pressable(onTap: onTap, scale: 1, pressedColor: colors.surface2, child: content);
  }
}
