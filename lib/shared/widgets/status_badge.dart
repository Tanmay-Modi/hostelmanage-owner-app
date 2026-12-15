import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Pill status badge (spec section 4) — height 22, pad 0 8, 11.5/600, an
/// optional 12px leading icon, tone-colored. [mini] shrinks it to height 18
/// at 10.5px (used inline next to text rather than as a standalone chip).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.tone, this.icon, this.mini = false});

  final String label;
  final AppTone tone;
  final IconData? icon;
  final bool mini;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = appToneColors(context, tone);
    return Container(
      height: mini ? 18 : 22,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(label, style: TextStyle(fontSize: mini ? 10.5 : 11.5, fontWeight: FontWeight.w600, letterSpacing: 0.12, color: fg)),
        ],
      ),
    );
  }
}

/// Dashed-border "this doesn't exist yet" badge (spec's `ConceptBadge`/
/// `SoonBadge`) — used on More-hub rows for Expenses/Maintenance schedule
/// until their backend exists.
class SoonBadge extends StatelessWidget {
  const SoonBadge({super.key, this.label = 'Soon'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        // Spec wants a dashed border; Flutter's Border has no dashed style
        // without a CustomPainter, so this is a solid approximation for now.
        border: Border.all(color: colors.textTertiary, width: 1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(label, style: TextStyle(fontSize: 10.5, color: colors.textSecondary)),
    );
  }
}
