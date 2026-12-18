import 'package:flutter/material.dart';

import '../../../shared/ui/ui.dart';

/// `.bed` — 22px status dot: occupied (filled), available (dashed), maintenance (hatched).
class BedDot extends StatelessWidget {
  const BedDot({super.key, required this.status, this.size = 22, this.radius});
  final String? status;
  final double size;
  final double? radius;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final r = radius ?? size / 2;
    switch (status) {
      case 'occupied':
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: c.primaryBtn, borderRadius: BorderRadius.circular(r)),
          alignment: Alignment.center,
          child: HmIcon('user', size: 13, sw: 2.4, color: Colors.white),
        );
      case 'available':
        return SizedBox(
          width: size,
          height: size,
          child: DashedBorder(
            color: c.successFill,
            radius: r,
            width: 1.5,
            dash: 3,
            gap: 2.5,
            child: Center(child: HmIcon(size > 30 ? 'bed' : 'plus', size: size > 30 ? 18 : 13, sw: 2.4, color: c.success)),
          ),
        );
      case 'reserved':
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: c.warningFill, borderRadius: BorderRadius.circular(r)),
          alignment: Alignment.center,
          child: HmIcon('clock', size: 12, sw: 2.2, color: Colors.white),
        );
      default:
        return ClipRRect(
          borderRadius: BorderRadius.circular(r),
          child: CustomPaint(
            size: Size(size, size),
            painter: Hatch(c.sunken, c.border, 3),
            child: SizedBox(width: size, height: size, child: Center(child: HmIcon('wrench', size: 12, sw: 2.2, color: c.text2))),
          ),
        );
    }
  }
}

/// `repeating-linear-gradient(135deg, a, a w, b w, b 2w)`.
class Hatch extends CustomPainter {
  Hatch(this.a, this.b, this.w);
  final Color a, b;
  final double w;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = a);
    final p = Paint()
      ..color = b
      ..strokeWidth = w;
    final step = w * 2 * 1.41421356;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), p);
    }
  }

  @override
  bool shouldRepaint(Hatch o) => o.a != a || o.b != b || o.w != w;
}
