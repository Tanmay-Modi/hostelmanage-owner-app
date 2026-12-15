import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class ChartBucket {
  const ChartBucket({required this.label, required this.primary, this.secondary});

  final String label;
  final double primary;
  final double? secondary;
}

/// Grouped bar chart — revenue (primary color) vs expense (muted) per month,
/// matching the design prototype's "Rent collected" chart view.
class RevenueExpenseBarChart extends StatelessWidget {
  const RevenueExpenseBarChart({super.key, required this.buckets, required this.maxValue});

  final List<ChartBucket> buckets;
  final double maxValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;

    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final bucket in buckets)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _Bar(heightFraction: bucket.primary / safeMax, color: colors.primary),
                        if (bucket.secondary != null) ...[
                          const SizedBox(width: 3),
                          _Bar(heightFraction: bucket.secondary! / safeMax, color: colors.textTertiary),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(bucket.label, style: TextStyle(fontSize: 11, color: colors.textSecondary)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.heightFraction, required this.color});

  final double heightFraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: heightFraction.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Container(
        width: 12,
        height: 140 * value,
        decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
      ),
    );
  }
}

/// Line chart — a single trend value per month (e.g. occupied beds),
/// matching the design prototype's "Occupancy" chart view.
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({super.key, required this.buckets, required this.maxValue});

  final List<ChartBucket> buckets;
  final double maxValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final safeMax = maxValue <= 0 ? 1.0 : maxValue;
    final values = buckets.map((b) => b.primary / safeMax).toList();

    return SizedBox(
      height: 180,
      child: Column(
        children: [
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) => CustomPaint(
                size: Size.infinite,
                painter: _LinePainter(
                  values: values,
                  progress: t,
                  lineColor: colors.success,
                  fillColor: colors.successSoft,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (final bucket in buckets)
                Expanded(child: Text(bucket.label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: colors.textSecondary))),
            ],
          ),
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({required this.values, required this.progress, required this.lineColor, required this.fillColor});

  final List<double> values;
  final double progress;
  final Color lineColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    if (values.length == 1) {
      final point = Offset(size.width / 2, size.height * (1 - values.first));
      canvas.drawCircle(point, 4, Paint()..color = lineColor);
      return;
    }

    final points = <Offset>[
      for (var i = 0; i < values.length; i++)
        Offset(size.width * i / (values.length - 1), size.height * (1 - values[i])),
    ];

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }

    final metric = path.computeMetrics().first;
    final partial = metric.extractPath(0, metric.length * progress);

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(partial, linePaint);

    final fillPath = Path.from(partial)
      ..lineTo(points.last.dx * progress, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(fillPath, Paint()..color = fillColor.withValues(alpha: 0.6));

    for (final p in points) {
      canvas.drawCircle(p, 4, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.values != values ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.fillColor != fillColor;
}
