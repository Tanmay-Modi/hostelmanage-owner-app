import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../core/theme/app_theme.dart';

enum ToastKind { success, info, error, warn }

/// `.toast` — top-of-screen dark pill with a colored icon circle, replacing
/// the default bottom [SnackBar] everywhere in the app (spec section B).
/// Supports stacking: calling this more than once in quick succession shows
/// each toast below the previous one instead of replacing it.
class AppToast {
  const AppToast._();

  static final List<OverlayEntry> _active = [];

  static void show(BuildContext context, String message, {ToastKind kind = ToastKind.info}) {
    final overlay = Overlay.of(context, rootOverlay: true);
    late final OverlayEntry entry;
    final index = _active.length;

    entry = OverlayEntry(
      builder: (context) => _ToastWidget(
        message: message,
        kind: kind,
        stackIndex: index,
        onDismissed: () {
          _active.remove(entry);
          entry.remove();
        },
      ),
    );

    _active.add(entry);
    overlay.insert(entry);
  }
}

class _ToastWidget extends StatefulWidget {
  const _ToastWidget({required this.message, required this.kind, required this.stackIndex, required this.onDismissed});

  final String message;
  final ToastKind kind;
  final int stackIndex;
  final VoidCallback onDismissed;

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.toastIn, reverseDuration: AppMotion.toastOut);
    _opacity = CurvedAnimation(parent: _controller, curve: AppMotion.spring, reverseCurve: AppMotion.ease);
    _offset = Tween<Offset>(begin: const Offset(0, -16), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: AppMotion.spring, reverseCurve: AppMotion.ease));
    _scale = Tween<double>(begin: 0.96, end: 1).animate(CurvedAnimation(parent: _controller, curve: AppMotion.spring, reverseCurve: AppMotion.ease));
    _controller.forward();
    Future.delayed(const Duration(milliseconds: 2400), () async {
      if (!mounted) return;
      await _controller.reverse();
      widget.onDismissed();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  (IconData, Color) _iconAndColor() => switch (widget.kind) {
        ToastKind.success => (LucideIcons.circle_check, const Color(0xFF3FA36B)),
        ToastKind.info => (LucideIcons.info, const Color(0xFFBF4E1E)),
        ToastKind.error => (LucideIcons.circle_x, const Color(0xFFE0574D)),
        ToastKind.warn => (LucideIcons.triangle_exclamation_point, const Color(0xFFEFA43A)),
      };

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (icon, iconColor) = _iconAndColor();
    final bg = dark ? const Color(0xFFF6EEE6) : const Color(0xFF2B1D14);
    final fg = dark ? const Color(0xFF2B1D14) : const Color(0xFFF6EEE6);

    return Positioned(
      top: MediaQuery.paddingOf(context).top + 6 + widget.stackIndex * 56.0,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _opacity,
          child: SlideTransition(
            position: _offset,
            child: ScaleTransition(
              scale: _scale,
              alignment: Alignment.topCenter,
              child: Center(
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 420),
                    padding: const EdgeInsets.fromLTRB(10, 10, 18, 10),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.pill), boxShadow: AppShadows.modal),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: iconColor, shape: BoxShape.circle),
                          child: Icon(icon, size: 14, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            widget.message,
                            style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
