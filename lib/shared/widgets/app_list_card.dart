import 'package:flutter/material.dart';

import '../ui/ui.dart';
import 'legacy_icons.dart';

/// Older list-row API, now drawn as the prototype's `.li` row inside a card.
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
  final bool highlighted;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Container(
        decoration: BoxDecoration(
          color: highlighted ? c.primarySoft : c.card,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: c.sh1,
        ),
        clipBehavior: Clip.antiAlias,
        child: HmListItem(
          leading: leading,
          titleWidget: Text(title, style: titleStyle ?? T.liTitle(context), maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: subtitle,
          trailing: trailing,
          chevron: onTap != null && trailing == null,
          onTap: onTap,
        ),
      ),
    );
  }
}

/// `.tile` with the Lucide equivalent of a legacy Material icon.
class AppListIcon extends StatelessWidget {
  const AppListIcon({super.key, required this.icon, this.color});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final name = lucideOf(icon);
    final tone = switch (name) {
      'calendar' || 'idcard' || 'users' || 'user' => Tone.indigo,
      'vault' || 'shield' || 'userCheck' => Tone.green,
      'logout' || 'list' => Tone.slate,
      'megaphone' || 'food' || 'sparkle' => Tone.amber,
      'swap' || 'layers' => Tone.violet,
      _ => Tone.blue,
    };
    return HmTile(icon: name, tone: tone, fg: color);
  }
}
