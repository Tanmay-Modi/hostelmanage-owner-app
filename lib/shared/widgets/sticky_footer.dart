import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Pinned-bottom footer (spec section 4) over a gradient fade from the
/// page background to transparent, so content scrolling underneath doesn't
/// hard-cut. Pad 12 16 (+ safe-area bottom inset), inner content capped at
/// 760px like the rest of the app on wide screens.
class StickyFooter extends StatelessWidget {
  const StickyFooter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return IgnorePointer(
      ignoring: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottomInset + 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [colors.background, colors.background, colors.background.withValues(alpha: 0)],
            stops: const [0, 0.7, 1],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: child,
          ),
        ),
      ),
    );
  }
}
