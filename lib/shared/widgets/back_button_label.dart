import 'package:flutter/material.dart';

import '../../core/icons/app_icons.dart';
import '../../core/theme/app_theme.dart';
import 'pressable.dart';

/// Chevron + label back button (spec section 4) — height 44, pad 0 10 0 4,
/// primary-colored, 0.6 opacity while pressed. [isModal] swaps it for a bare
/// X icon (no label), matching how modal screens dismiss.
class BackButtonLabel extends StatefulWidget {
  const BackButtonLabel({super.key, this.label = 'Back', this.isModal = false, this.onPressed});

  final String label;
  final bool isModal;
  final VoidCallback? onPressed;

  @override
  State<BackButtonLabel> createState() => _BackButtonLabelState();
}

class _BackButtonLabelState extends State<BackButtonLabel> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onTap = widget.onPressed ?? (Navigator.of(context).canPop() ? () => Navigator.of(context).pop() : null);
    if (onTap == null) return const SizedBox(width: 44, height: 44);

    final child = widget.isModal
        ? SizedBox(
            width: 44,
            height: 44,
            child: Center(child: AppIconView(AppIcon.x, size: 22, stroke: 2, color: colors.primary)),
          )
        : Container(
            height: 44,
            padding: const EdgeInsets.fromLTRB(4, 0, 10, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIconView(AppIcon.left, size: 26, stroke: 2, color: colors.primary),
                const SizedBox(width: 2),
                Text(widget.label, style: TextStyle(color: colors.primary, fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedOpacity(
        opacity: _pressed ? 0.6 : 1,
        duration: AppMotion.press,
        child: child,
      ),
    );
  }
}
