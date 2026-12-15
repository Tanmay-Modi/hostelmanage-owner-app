import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Uppercase eyebrow label (12/800, +0.72 letterSpacing) — spec section 4's
/// `OverlineLabel`. 4px side inset, 8px gap to whatever follows it.
class OverlineLabel extends StatelessWidget {
  const OverlineLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.72, color: context.colors.textSecondary),
      ),
    );
  }
}
