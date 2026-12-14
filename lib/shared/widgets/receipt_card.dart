import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A card with a torn/perforated divider — the design prototype's "receipt"
/// look for a payment/invoice detail. [top] is the emphasis section (amount +
/// status), [bottom] the itemized details, separated by a dashed line with a
/// semicircle notch cut into each side edge.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.top, required this.bottom});

  final Widget top;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.raised,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: top),
          CustomPaint(painter: _ReceiptDividerPainter(), child: const SizedBox(height: 24, width: double.infinity)),
          Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: bottom),
        ],
      ),
    );
  }
}

class _ReceiptDividerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final notchPaint = Paint()..color = AppColors.background;
    const notchRadius = 12.0;
    canvas.drawCircle(Offset(0, size.height / 2), notchRadius, notchPaint);
    canvas.drawCircle(Offset(size.width, size.height / 2), notchRadius, notchPaint);

    final dashPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1.5;
    const dashWidth = 6.0;
    const dashSpace = 5.0;
    var x = notchRadius + dashSpace;
    final y = size.height / 2;
    while (x < size.width - notchRadius) {
      canvas.drawLine(Offset(x, y), Offset(x + dashWidth, y), dashPaint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
