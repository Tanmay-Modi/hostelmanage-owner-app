import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'hm_core.dart';
import 'hm_icon_paths.dart';
import 'hm_widgets.dart';
import '../../core/l10n/l10n.dart';

/// `emptyArt(kind)` — 120×96 illustration: shadow ellipse, soft square,
/// inner card, two dots, and an icon on top.
class EmptyArt extends StatelessWidget {
  const EmptyArt({super.key, this.kind = 'box'});
  final String kind;

  static const _icons = {'box': 'layers', 'users': 'users', 'pay': 'receipt', 'search': 'search', 'bell': 'bell', 'ok': 'checkCircle', 'net': 'wifiOff', 'room': 'door'};

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      width: 120,
      height: 96,
      child: Stack(alignment: Alignment.topCenter, children: [
        CustomPaint(size: const Size(120, 96), painter: _EmptyArtPainter(c)),
        Positioned(top: 30, child: HmIcon(_icons[kind] ?? (kHmIconPaths.containsKey(kind) ? kind : 'layers'), size: 30, sw: 1.8, color: c.primary)),
      ]),
    );
  }
}

class _EmptyArtPainter extends CustomPainter {
  _EmptyArtPainter(this.c);
  final HmPalette c;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(Rect.fromCenter(center: const Offset(60, 86), width: 76, height: 12), Paint()..color = c.sunken);
    canvas.drawRRect(RRect.fromLTRBR(26, 14, 94, 76, const Radius.circular(18)), Paint()..color = c.primarySoft);
    final inner = RRect.fromLTRBR(36, 24, 84, 66, const Radius.circular(12));
    canvas.drawRRect(inner, Paint()..color = c.card);
    canvas.drawRRect(inner, Paint()
      ..color = c.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1);
    canvas.drawCircle(const Offset(96, 20), 4, Paint()..color = c.warningFill.withValues(alpha: .6));
    canvas.drawCircle(const Offset(18, 40), 3, Paint()..color = c.successFill.withValues(alpha: .6));
  }

  @override
  bool shouldRepaint(covariant _EmptyArtPainter o) => o.c != c;
}

/// `.empty` — art, 17px title, 14px muted message (max 280), optional button.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.kind = 'box', required this.title, required this.message, this.action, this.padding = const EdgeInsets.fromLTRB(24, 36, 24, 36)});
  final String kind;
  final String title;
  final String message;
  final Widget? action;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: padding,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        EmptyArt(kind: kind),
        const SizedBox(height: 14),
        Text(title, textAlign: TextAlign.center, style: hmText(17, w: 700, color: c.text)),
        const SizedBox(height: 6),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 280), child: Text(message, textAlign: TextAlign.center, style: hmText(14, color: c.text2, height: 1.45))),
        if (action != null) ...[const SizedBox(height: 16), action!],
      ]),
    );
  }
}

/// `.card` wrapping an [EmptyState].
class EmptyCard extends StatelessWidget {
  const EmptyCard({super.key, this.kind = 'box', required this.title, required this.message, this.action});
  final String kind, title, message;
  final Widget? action;
  @override
  Widget build(BuildContext context) => HmCard(padding: EdgeInsets.zero, child: SizedBox(width: double.infinity, child: EmptyState(kind: kind, title: title, message: message, action: action)));
}

/// Network/API error state (the prototype's "network" state: wifiOff art,
/// "Couldn't load …", primary "Try again" button).
class ErrorCard extends StatelessWidget {
  const ErrorCard({super.key, required this.what, this.onRetry, this.message});
  final String what;
  final VoidCallback? onRetry;
  final String? message;
  @override
  Widget build(BuildContext context) => EmptyCard(
        kind: 'net',
        title: tr('Couldn’t load {0}', [tr(what)]),
        message: message ?? tr('Check your internet connection and try again. Your saved data is safe.'),
        action: onRetry == null ? null : HmButton(label: tr('Try again'), icon: 'refresh', size: BtnSize.md, onTap: onRetry),
      );
}

/// `.sk` — shimmer block: sunken → (sunken 40% + card) → sunken, 1.1s linear.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.width, this.height = 12, this.radius = 10, this.circle = false});
  final double? width;
  final double height;
  final double radius;
  final bool circle;
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AppDurations.shimmer)..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final mid = Color.lerp(c.card, c.sunken, .4)!;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        // background-size 200%, position 200% → -200%: gradient sweeps right→left
        final x = 2 - 4 * _c.value; // -2..2 in alignment units across a 2x-wide band
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.circle ? null : BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(x - 2, 0),
              end: Alignment(x + 2, 0),
              colors: [c.sunken, mid, c.sunken, mid, c.sunken],
              stops: const [0, .25, .5, .75, 1],
              tileMode: TileMode.repeated,
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton list rows (state gallery "skeleton": 7 rows of avatar + 2 lines + pill).
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.rows = 7, this.header = true});
  final int rows;
  final bool header;
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (header) ...[
        const Skeleton(height: 44, radius: 13),
        const SizedBox(height: 12),
        const Row(children: [Skeleton(width: 80, height: 36, radius: 999), SizedBox(width: 8), Skeleton(width: 80, height: 36, radius: 999), SizedBox(width: 8), Skeleton(width: 80, height: 36, radius: 999)]),
        const SizedBox(height: 16),
      ],
      HmList(children: [
        for (var i = 0; i < rows; i++)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              Skeleton(width: 42, height: 42, circle: true),
              SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [FractionallySizedBox(widthFactor: .6, child: Skeleton(height: 13)), SizedBox(height: 6), FractionallySizedBox(widthFactor: .4, child: Skeleton(height: 11))])),
              SizedBox(width: 12),
              Skeleton(width: 56, height: 22, radius: 999),
            ]),
          ),
      ]),
    ]);
  }
}

// ─── Bars, rings, charts ───────────────────────────────────────────────────
/// Animates 0→1 once on first build (CSS `animation: grow .9s var(--ease)`).
class _Grow extends StatelessWidget {
  const _Grow({required this.builder, this.delay = Duration.zero});
  final Widget Function(double t) builder;
  final Duration delay;
  Duration get duration => AppDurations.bar;
  @override
  Widget build(BuildContext context) {
    final total = duration + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (_, v, __) {
        final ms = v * total.inMilliseconds - delay.inMilliseconds;
        final p = (ms / duration.inMilliseconds).clamp(0.0, 1.0);
        return builder(kEase.transform(p));
      },
    );
  }
}

/// `.bar` — 8px sunken track with a growing fill.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, this.height = 8, this.color, this.track});
  final double value;
  final double height;
  final Color? color;
  final Color? track;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      height: height,
      decoration: BoxDecoration(color: track ?? c.sunken, borderRadius: BorderRadius.circular(height / 2)),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.centerLeft,
      child: _Grow(builder: (t) => FractionallySizedBox(widthFactor: (value.clamp(0, 1)) * t, child: Container(decoration: BoxDecoration(color: color ?? c.primaryBtn, borderRadius: BorderRadius.circular(height / 2))))),
    );
  }
}

/// `.stackbar` — segments with 2px gaps, each growing from the left.
class StackBar extends StatelessWidget {
  const StackBar({super.key, required this.parts, this.height = 10, this.radius = 5, this.track, this.segmentRadius});
  final List<(double, Color)> parts; // fraction of total width
  final double height;
  final double radius;
  final Color? track;
  final double? segmentRadius;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(radius)),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(builder: (_, cons) {
        final shown = parts.where((p) => p.$1 > 0).toList();
        // Room for the 2px gaps so a full bar never overflows.
        final w = math.max(0.0, cons.maxWidth - 2 * math.max(0, shown.length - 1));
        return Row(children: [
          for (var i = 0; i < shown.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            _Grow(
              delay: Duration(milliseconds: 100 * i),
              builder: (t) => Container(
                width: math.max(0, math.min(1.0, shown[i].$1) * w * t),
                height: height,
                decoration: BoxDecoration(color: shown[i].$2, borderRadius: segmentRadius == null ? null : BorderRadius.circular(segmentRadius!)),
              ),
            ),
          ],
        ]);
      }),
    );
  }
}

/// `ring()` — circular progress from 12 o'clock, round cap, 1.1s ease.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.pct, this.size = 96, this.stroke = 10, required this.color, required this.track, this.center});
  final double pct;
  final double size, stroke;
  final Color color, track;
  final Widget? center;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: pct.clamp(0, 100) / 100),
          duration: AppDurations.ring,
          curve: kEase,
          builder: (_, v, __) => CustomPaint(size: Size.square(size), painter: _RingPainter(v, stroke, color, track)),
        ),
        if (center != null) center!,
      ]),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.stroke, this.color, this.track);
  final double v, stroke;
  final Color color, track;
  @override
  void paint(Canvas canvas, Size s) {
    final r = (s.width - stroke) / 2;
    final ctr = s.center(Offset.zero);
    canvas.drawCircle(ctr, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track);
    if (v <= 0) return;
    canvas.drawArc(Rect.fromCircle(center: ctr, radius: r), -math.pi / 2, 2 * math.pi * v, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.v != v || o.color != color || o.track != track;
}

class ChartPoint {
  const ChartPoint(this.label, this.value, {this.secondary, this.extra});
  final String label;
  final double value;
  final double? secondary; // expected (bar chart back bar)
  final String? extra; // tooltip suffix e.g. "94 tenants"
}

/// `barChart()` — 320-wide viewBox, 26px axis gutter, dashed grid at 0/50/100%,
/// back bars (expected) + front bars (collected), staggered grow from the
/// bottom (800ms, 40ms per bar, +80ms for the front). Tap/drag shows a tip.
class HmBarChart extends StatefulWidget {
  const HmBarChart({super.key, required this.data, this.height = 150, this.highlight = -1, required this.fmt});
  final List<ChartPoint> data;
  final double height;
  final int highlight;
  final String Function(double) fmt;
  @override
  State<HmBarChart> createState() => _HmBarChartState();
}

class _HmBarChartState extends State<HmBarChart> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: 800 + 80 + 40 * widget.data.length))..forward();
  int? _sel;
  DateTime _selAt = DateTime(0);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _pick(Offset p, double w) {
    const pad = 26.0, vw = 320.0;
    final x = p.dx / w * vw;
    final n = widget.data.length;
    final i = ((x - pad) / ((vw - pad) / n)).floor().clamp(0, n - 1);
    setState(() {
      _sel = i;
      _selAt = DateTime.now();
    });
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted && DateTime.now().difference(_selAt).inMilliseconds >= 2590) setState(() => _sel = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return LayoutBuilder(builder: (ctx, cons) {
      final w = cons.maxWidth;
      final scale = w / 320;
      final h = (widget.height + 32) * scale;
      final sel = _sel;
      return GestureDetector(
        onTapDown: (d) => _pick(d.localPosition, w),
        onHorizontalDragUpdate: (d) => _pick(d.localPosition, w),
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(clipBehavior: Clip.none, children: [
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) => CustomPaint(size: Size(w, h), painter: _BarPainter(widget.data, widget.height, widget.highlight, sel, _c.value * _c.duration!.inMilliseconds, c, widget.fmt)),
            ),
            if (sel != null) _ChartTip(left: ((26 + (sel + .5) * (320 - 26) / widget.data.length) * scale).clamp(60, w - 60), text: '${widget.data[sel].label}: ${widget.fmt(widget.data[sel].value)}${widget.data[sel].secondary != null && widget.data[sel].secondary! > 0 ? tr(' of {0}', [widget.fmt(widget.data[sel].secondary!)]) : ''}'),
          ]),
        ),
      );
    });
  }
}

class _ChartTip extends StatelessWidget {
  const _ChartTip({required this.left, required this.text});
  final double left;
  final String text;
  @override
  Widget build(BuildContext context) {
    final dark = context.c.isDark;
    return Positioned(
      left: left,
      top: 6,
      child: FractionalTranslation(
        translation: const Offset(-.5, -1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(color: dark ? const Color(0xFFF6EEE6) : const Color(0xFF2B1D14), borderRadius: BorderRadius.circular(9)),
          child: Text(text, style: hmText(12, w: 600, color: dark ? const Color(0xFF2B1D14) : Colors.white)),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.data, this.h, this.hl, this.sel, this.ms, this.c, this.fmt);
  final List<ChartPoint> data;
  final double h;
  final int hl;
  final int? sel;
  final double ms;
  final HmPalette c;
  final String Function(double) fmt;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 320;
    canvas.scale(s);
    canvas.translate(0, 10); // viewBox starts at y=-10
    const pad = 26.0, vw = 320.0;
    final maxV = data.fold<double>(0, (m, d) => math.max(m, math.max(d.value, d.secondary ?? 0))) * 1.1;
    final max = maxV == 0 ? 1.0 : maxV;
    final bw = (vw - pad) / data.length;
    for (final f in [0.0, .5, 1.0]) {
      final t = max * f;
      final y = h - t / max * h;
      final lp = Paint()
        ..color = c.border
        ..strokeWidth = 1;
      if (t == 0) {
        canvas.drawLine(Offset(pad, y), Offset(vw, y), lp);
      } else {
        for (double x = pad; x < vw; x += 7) {
          canvas.drawLine(Offset(x, y), Offset(math.min(x + 3, vw), y), lp);
        }
      }
      _text(canvas, t == 0 ? '0' : inrS((t / 1000).round() * 1000).replaceAll('.00', ''), Offset(0, y + 4), 10, c.text2, align: TextAlign.left, baseline: true);
    }
    for (var i = 0; i < data.length; i++) {
      final d = data[i];
      final x = pad + i * bw + bw * .2, w = bw * .6;
      double grow(int delay) => kEase.transform(((ms - delay) / 800).clamp(0, 1));
      if (d.secondary != null) {
        final h2 = d.secondary! / max * h * grow(i * 40);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, h - h2, w, h2), const Radius.circular(6)), Paint()..color = c.sunken);
      }
      final h1 = d.value / max * h * grow(i * 40 + 80);
      final op = sel != null ? (sel == i ? 1.0 : .45) : (hl < 0 || i == hl ? 1.0 : .55);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, h - h1, w, h1), const Radius.circular(6)), Paint()..color = c.primaryBtn.withValues(alpha: op));
      _text(canvas, d.label, Offset(x + w / 2, h + 16), 11, c.text2, align: TextAlign.center, baseline: true, w: i == hl ? 700 : 500);
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter o) => true;
}

void _text(Canvas canvas, String s, Offset at, double size, Color color, {TextAlign align = TextAlign.left, bool baseline = false, double w = 400}) {
  final tp = TextPainter(text: TextSpan(text: s, style: hmText(size, w: w, color: color)), textDirection: TextDirection.ltr)..layout();
  var dx = at.dx;
  if (align == TextAlign.center) dx -= tp.width / 2;
  final dy = baseline ? at.dy - tp.computeDistanceToActualBaseline(TextBaseline.alphabetic) : at.dy;
  tp.paint(canvas, Offset(dx, dy));
}

/// `lineChart()` — green line drawn over 1.2s with a fading area fill,
/// dots (last one larger), dashed grid at min/mid/max.
class HmLineChart extends StatefulWidget {
  const HmLineChart({super.key, required this.data, this.height = 120, this.min = 50, this.max = 100, required this.fmt});
  final List<ChartPoint> data;
  final double height, min, max;
  final String Function(double) fmt;
  @override
  State<HmLineChart> createState() => _HmLineChartState();
}

class _HmLineChartState extends State<HmLineChart> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AppDurations.chartLine)..forward();
  int? _sel;
  DateTime _at = DateTime(0);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _pick(Offset p, double w) {
    const pad = 26.0, vw = 320.0;
    final n = widget.data.length;
    if (n < 2) return;
    final x = p.dx / w * vw;
    final i = ((x - pad) / ((vw - pad - 10) / (n - 1))).round().clamp(0, n - 1);
    setState(() {
      _sel = i;
      _at = DateTime.now();
    });
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted && DateTime.now().difference(_at).inMilliseconds >= 2590) setState(() => _sel = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return LayoutBuilder(builder: (ctx, cons) {
      final w = cons.maxWidth;
      final s = w / 320;
      final h = (widget.height + 32) * s;
      final n = widget.data.length;
      final sel = _sel;
      return GestureDetector(
        onTapDown: (d) => _pick(d.localPosition, w),
        onHorizontalDragUpdate: (d) => _pick(d.localPosition, w),
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(clipBehavior: Clip.none, children: [
            AnimatedBuilder(animation: _c, builder: (_, __) => CustomPaint(size: Size(w, h), painter: _LinePainter(widget.data, widget.height, widget.min, widget.max, kEase.transform(_c.value), sel, c))),
            if (sel != null && n > 1)
              _ChartTip(
                left: ((26 + sel * (320 - 26 - 10) / (n - 1)) * s).clamp(60, w - 60),
                text: '${widget.data[sel].label}: ${widget.fmt(widget.data[sel].value)}${widget.data[sel].extra != null ? ' · ${widget.data[sel].extra}' : ''}',
              ),
          ]),
        ),
      );
    });
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.data, this.h, this.min, this.max, this.t, this.sel, this.c);
  final List<ChartPoint> data;
  final double h, min, max, t;
  final int? sel;
  final HmPalette c;
  static const green = Color(0xFF3FA36B);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 320;
    canvas.scale(s);
    canvas.translate(0, 10);
    const pad = 26.0, vw = 320.0;
    final n = data.length;
    if (n == 0) return;
    double xs(int i) => n == 1 ? pad : pad + i * (vw - pad - 10) / (n - 1);
    double ys(double v) => h - (v - min) / (max - min) * h;
    for (final tk in [min, (min + max) / 2, max]) {
      final y = ys(tk);
      final lp = Paint()
        ..color = c.border
        ..strokeWidth = 1;
      for (double x = pad; x < vw; x += 7) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + 3, vw), y), lp);
      }
      _text(canvas, '${tk % 1 == 0 ? tk.toInt() : tk}%', Offset(0, y + 4), 10, c.text2, baseline: true);
    }
    final pts = [for (var i = 0; i < n; i++) Offset(xs(i), ys(data[i].value.clamp(min, max)))];
    final line = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (final p in pts.skip(1)) {
      line.lineTo(p.dx, p.dy);
    }
    final area = Path.from(line)
      ..lineTo(pts.last.dx, h)
      ..lineTo(pts.first.dx, h)
      ..close();
    canvas.drawPath(area, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [green.withValues(alpha: .25), green.withValues(alpha: 0)]).createShader(Rect.fromLTWH(0, 0, vw, h)));
    // stroke-dasharray 900 drawn over 1.2s
    final m = line.computeMetrics().fold<Path>(Path(), (acc, mm) => acc..addPath(mm.extractPath(0, math.min(mm.length, 900 * t)), Offset.zero));
    canvas.drawPath(m, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = green);
    for (var i = 0; i < n; i++) {
      final r = i == n - 1 ? 4.5 : 3.0;
      canvas.drawCircle(pts[i], r, Paint()..color = c.card);
      canvas.drawCircle(pts[i], r, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = green);
      _text(canvas, data[i].label, Offset(pts[i].dx, h + 16), 11, c.text2, align: TextAlign.center, baseline: true);
    }
    if (sel != null) {
      final x = pts[sel!].dx;
      final p = Paint()
        ..color = c.text3
        ..strokeWidth = 1;
      for (double y = 0; y < h; y += 5) {
        canvas.drawLine(Offset(x, y), Offset(x, math.min(y + 2, h)), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter o) => true;
}

/// `.legend` row.
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.items, this.trailing});
  final List<(Color, String, bool)> items; // (color, label, outlined)
  final String? trailing;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 14, runSpacing: 4, children: [
        for (final it in items)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: it.$1, borderRadius: BorderRadius.circular(3), border: it.$3 ? Border.all(color: c.border) : null)),
            const SizedBox(width: 6),
            Text(it.$2, style: hmText(12.5, color: c.text2)),
          ]),
        if (trailing != null) Text(trailing!, style: hmText(12.5, color: c.text2)),
      ]),
    );
  }
}
