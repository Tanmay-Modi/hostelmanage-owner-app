import 'package:flutter/material.dart';

import '../ui/ui.dart';
import 'legacy_icons.dart';

/// Older stat tile API, now the prototype's `.fin-tile`.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.icon, this.valueColor});

  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return FinTile(children: [
      if (icon != null) HmTile(icon: lucideOf(icon!), size: 36, iconSize: 18, fg: valueColor),
      Text(value, style: hmText(20, w: 800, ls: -.01, color: valueColor ?? c.text, tabular: true)),
      Text(label, style: hmText(12.5, w: 600, color: c.text2)),
    ]);
  }
}
