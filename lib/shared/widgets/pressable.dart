import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Wraps any tappable with a scale-down press animation instead of a
/// Material ink ripple (spec section 4: "never ink ripple"). Use this under
/// every new tappable going forward; existing `InkWell` usages migrate to
/// this as their screens are rebuilt in Phase E.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.975,
    this.pressedColor,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// How far the child shrinks on press. Spec values: card 0.975, button
  /// 0.97, icon button 0.92, quick-action icon 0.88, bed slot 0.97.
  final double scale;

  /// Optional background shown under [child] while pressed (e.g.
  /// `AppIconButton`'s `sunken` flash).
  final Color? pressedColor;
  final BorderRadius? borderRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (widget.onTap == null && widget.onLongPress == null) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    Widget content = AnimatedScale(
      scale: _pressed ? widget.scale : 1,
      duration: AppMotion.press,
      curve: AppMotion.ease,
      child: widget.child,
    );

    if (widget.pressedColor != null) {
      content = AnimatedContainer(
        duration: AppMotion.press,
        curve: AppMotion.ease,
        decoration: BoxDecoration(
          color: _pressed ? widget.pressedColor : Colors.transparent,
          borderRadius: widget.borderRadius,
        ),
        child: content,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: content,
    );
  }
}
