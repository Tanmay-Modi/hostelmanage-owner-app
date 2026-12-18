import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class FadeInItem extends StatefulWidget {
  const FadeInItem({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<FadeInItem> createState() => _FadeInItemState();
}

class _FadeInItemState extends State<FadeInItem> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final Animation<double> _curved = CurvedAnimation(parent: _controller, curve: kEase);

  @override
  void initState() {
    super.initState();
    // .stagger > *:nth-child(n) delays: 0, 30ms, 60ms, 90ms, 120ms, 150ms, then 180ms cap
    final delay = Duration(milliseconds: 30 * widget.index.clamp(0, 6));
    Future.delayed(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curved,
      child: widget.child,
      builder: (context, child) {
        return Opacity(
          opacity: _curved.value,
          child: Transform.translate(offset: Offset(0, (1 - _curved.value) * 14), child: child),
        );
      },
    );
  }
}
