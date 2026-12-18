import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'app_button.dart';
import 'app_sheet.dart';

/// Header-less sheet (spec section 4) celebrating a completed action — an
/// animated check (circle stroke draws first, then the check path), a
/// title, a message, and up to two buttons. `primaryAction`/
/// `secondaryAction` both close the sheet before running (matching the
/// prototype's own behavior: close → then navigate/do the next thing).
class SuccessSheet {
  const SuccessSheet._();

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    String primaryLabel = 'Done',
    VoidCallback? primaryAction,
    String? secondaryLabel,
    VoidCallback? secondaryAction,
  }) {
    return AppSheet.show<void>(
      context,
      bodyBuilder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 8),
          const _AnimatedCheck(),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 14, 0, 6),
            child: Text(title, textAlign: TextAlign.center, style: AppText.successTitle(context)),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 290),
              child: Text(message, textAlign: TextAlign.center, style: TextStyle(color: context.colors.textSecondary, fontSize: 14)),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                AppButton(
                  label: primaryLabel,
                  block: true,
                  onPressed: () {
                    Navigator.of(context).pop();
                    primaryAction?.call();
                  },
                ),
                if (secondaryLabel != null) ...[
                  const SizedBox(height: 8),
                  AppButton(
                    label: secondaryLabel,
                    variant: AppButtonVariant.ghost,
                    block: true,
                    onPressed: () {
                      Navigator.of(context).pop();
                      secondaryAction?.call();
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedCheck extends StatefulWidget {
  const _AnimatedCheck();

  @override
  State<_AnimatedCheck> createState() => _AnimatedCheckState();
}

class _AnimatedCheckState extends State<_AnimatedCheck> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _circle;
  late final Animation<double> _check;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));
    _circle = CurvedAnimation(parent: _controller, curve: const Interval(0, 500 / 750, curve: Curves.easeOut));
    _check = CurvedAnimation(parent: _controller, curve: const Interval(400 / 750, 1, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final successFill = context.colors.successFill;
    final successSoft = context.colors.successSoft;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        size: const Size(84, 84),
        painter: _CheckPainter(circleProgress: _circle.value, checkProgress: _check.value, stroke: successFill, fill: successSoft),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.circleProgress, required this.checkProgress, required this.stroke, required this.fill});

  final double circleProgress;
  final double checkProgress;
  final Color stroke;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 3;

    if (circleProgress > 0) {
      canvas.drawCircle(center, radius, Paint()..color = fill.withValues(alpha: fill.a * circleProgress));
      final circlePaint = Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -1.5708,
        6.2832 * circleProgress,
        false,
        circlePaint,
      );
    }

    if (checkProgress > 0) {
      final path = Path()
        ..moveTo(size.width * 0.27, size.height * 0.52)
        ..lineTo(size.width * 0.44, size.height * 0.69)
        ..lineTo(size.width * 0.75, size.height * 0.33);
      final metrics = path.computeMetrics().first;
      final extracted = metrics.extractPath(0, metrics.length * checkProgress);
      canvas.drawPath(
        extracted,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CheckPainter oldDelegate) =>
      oldDelegate.circleProgress != circleProgress || oldDelegate.checkProgress != checkProgress;
}
