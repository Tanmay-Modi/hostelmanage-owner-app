import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_theme.dart';
import 'hm_icon_paths.dart';
import '../../core/l10n/l10n.dart';

/// Outline icon from the prototype's own icon set (`ic(name, size, sw)`):
/// 24px viewBox, round caps/joins, stroke = currentColor.
class HmIcon extends StatelessWidget {
  const HmIcon(this.name, {super.key, this.size = 20, this.sw = 1.8, this.color});

  final String name;
  final double size;
  final double sw;
  final Color? color;

  static final Map<String, String> _cache = {};

  static String _svg(String name, double sw) {
    final key = '$name@$sw';
    return _cache.putIfAbsent(
      key,
      () => '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" '
          'stroke-width="$sw" stroke-linecap="round" stroke-linejoin="round">${kHmIconPaths[name] ?? ''}</svg>',
    );
  }

  @override
  Widget build(BuildContext context) {
    final col = color ?? IconTheme.of(context).color ?? DefaultTextStyle.of(context).style.color ?? context.c.text;
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(
        _svg(name, sw),
        width: size,
        height: size,
        theme: SvgTheme(currentColor: col),
      ),
    );
  }
}

/// The house mark (`LOGO(s)` in the prototype), drawn white on the gradient tile.
class HmLogoMark extends StatelessWidget {
  const HmLogoMark({super.key, this.size = 26});
  final double size;

  static const _svg = '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32" fill="none">'
      '<path d="M6 14.5 16 6l10 8.5V26a1.5 1.5 0 0 1-1.5 1.5h-17A1.5 1.5 0 0 1 6 26Z" fill="#ffffff" fill-opacity=".14" stroke="#fff" stroke-width="2.2" stroke-linejoin="round"/>'
      '<path d="M11 27.5v-6.5a1.5 1.5 0 0 1 1.5-1.5h7a1.5 1.5 0 0 1 1.5 1.5v6.5" stroke="#fff" stroke-width="2.2"/>'
      '<path d="M11 23.5h10" stroke="#FFD3B6" stroke-width="2.2"/>'
      '<circle cx="16" cy="14.5" r="2.2" fill="#FFD3B6"/></svg>';

  @override
  Widget build(BuildContext context) => SvgPicture.string(_svg, width: size, height: size);
}

/// `.logo` — 150° gradient tile with glow and a 1px inset highlight.
class HmLogoTile extends StatelessWidget {
  const HmLogoTile({super.key, this.size = 48, this.radius = 17, this.markSize = 28});
  final double size;
  final double radius;
  final double markSize;

  /// The brand mark (same artwork as the app icon).
  static const markAsset = 'assets/branding/app_mark.png';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: AppShadows.logo,
      ),
      alignment: Alignment.center,
      child: Image.asset(markAsset, height: markSize, fit: BoxFit.contain, filterQuality: FilterQuality.medium, semanticLabel: 'Hostel Manage'),
    );
  }
}

/// A CSS `linear-gradient(<angle>deg, ...)` with the exact CSS gradient-line
/// geometry (corner-to-corner projection), for any box aspect ratio.
class CssLinearGradient extends LinearGradient {
  const CssLinearGradient(this.angle, List<Color> colors, {List<double>? stops}) : super(colors: colors, stops: stops);

  final double angle;

  @override
  ui.Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final a = angle * math.pi / 180;
    final dx = math.sin(a), dy = -math.cos(a);
    final half = ((rect.width * dx).abs() + (rect.height * dy).abs()) / 2;
    final c = rect.center;
    return ui.Gradient.linear(
      Offset(c.dx - dx * half, c.dy - dy * half),
      Offset(c.dx + dx * half, c.dy + dy * half),
      colors,
      stops,
    );
  }
}

/// `.pressable` (scale .975, 140ms ease) and `.btn:active` (scale .97).
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = .975, this.enabled = true, this.onLongPress});

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool enabled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && (widget.onTap != null || widget.onLongPress != null);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: active ? (_) => _set(true) : null,
      onTapUp: active ? (_) => _set(false) : null,
      onTapCancel: active ? () => _set(false) : null,
      onTap: active ? widget.onTap : null,
      onLongPress: active ? widget.onLongPress : null,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: AppDurations.press,
        curve: kEase,
        child: widget.child,
      ),
    );
  }
}

/// Generic tap target that changes its background while pressed
/// (`.li:active{background:var(--card-2)}`, `.icon-btn:active`).
class PressHighlight extends StatefulWidget {
  const PressHighlight({super.key, required this.builder, this.onTap});
  final Widget Function(BuildContext context, bool pressed) builder;
  final VoidCallback? onTap;

  @override
  State<PressHighlight> createState() => _PressHighlightState();
}

class _PressHighlightState extends State<PressHighlight> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: on ? (_) => setState(() => _down = true) : null,
      onTapUp: on ? (_) => setState(() => _down = false) : null,
      onTapCancel: on ? () => setState(() => _down = false) : null,
      onTap: widget.onTap,
      child: widget.builder(context, _down),
    );
  }
}

/// `@keyframes fadeIn {from{opacity:0;transform:translateY(6px)}}` with an
/// optional delay — used by `.stagger`, `.count-in`, `.screen.fade`.
class FadeInUp extends StatefulWidget {
  const FadeInUp({super.key, required this.child, this.delay = Duration.zero, this.duration = AppDurations.stagger, this.dy = 6});
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double dy;

  @override
  State<FadeInUp> createState() => _FadeInUpState();
}

class _FadeInUpState extends State<FadeInUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: kEase);
    return AnimatedBuilder(
      animation: a,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: a.value,
        child: Transform.translate(offset: Offset(0, widget.dy * (1 - a.value)), child: child),
      ),
    );
  }
}

/// `.stagger > *` delays: 0, 30, 60, 90, 120, 150, then 180ms for the rest.
Duration staggerDelay(int i) => Duration(milliseconds: math.min(i, 6) * 30);

/// `animateNumbers`: counts up over 800ms with easeOutCubic.
class CountUp extends StatefulWidget {
  const CountUp({super.key, required this.value, required this.format, this.style});
  final double value;
  final String Function(double v) format;
  final TextStyle? style;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AppDurations.count)..forward();
  double _from = 0;

  @override
  void didUpdateWidget(covariant CountUp old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _from = old.value;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final p = _c.value;
        final e = 1 - math.pow(1 - p, 3).toDouble();
        return Text(widget.format(_from + (widget.value - _from) * e), style: widget.style);
      },
    );
  }
}

/// `.shake` keyframes: 0→-6→6→-6→6→0 px over 400ms.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.child, required this.trigger});
  final Widget child;
  final int trigger;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: AppDurations.shake);

  @override
  void didUpdateWidget(covariant Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _x(double t) {
    // keyframes at 20/40/60/80%; linear interpolation between them (CSS default ease applies per segment, close enough at 80ms steps)
    const pts = [0.0, -6.0, 6.0, -6.0, 6.0, 0.0];
    final seg = (t * 5).clamp(0.0, 4.9999);
    final i = seg.floor();
    final f = Curves.ease.transform(seg - i);
    return pts[i] + (pts[i + 1] - pts[i]) * f;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) => Transform.translate(offset: Offset(_c.isAnimating ? _x(_c.value) : 0, 0), child: child),
      );
}

// ─── Formatting helpers (prototype's inr / inrS / dfmt / tfmt / ago) ──────
List<String> get kMonths => [tr('Jan'), tr('Feb'), tr('Mar'), tr('Apr'), tr('May'), tr('Jun'), tr('Jul'), tr('Aug'), tr('Sep'), tr('Oct'), tr('Nov'), tr('Dec')];
List<String> get kFullMonths => [tr('January'), tr('February'), tr('March'), tr('April'), tr('May'), tr('June'), tr('July'), tr('August'), tr('September'), tr('October'), tr('November'), tr('December')];
List<String> get kDays => [tr('Monday'), tr('Tuesday'), tr('Wednesday'), tr('Thursday'), tr('Friday'), tr('Saturday'), tr('Sunday')];

List<String> get kShortDays => [tr('Mon'), tr('Tue'), tr('Wed'), tr('Thu'), tr('Fri'), tr('Sat'), tr('Sun')];

/// Indian digit grouping: 4,85,000.
String groupIn(num n) {
  final neg = n < 0;
  final s = n.abs().round().toString();
  if (s.length <= 3) return '${neg ? '-' : ''}$s';
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${neg ? '-' : ''}${parts.join(',')},$last3';
}

String inr(num n) => '₹${groupIn(n)}';

String inrS(num n) {
  String trim(String s) => s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
  if (n >= 100000) return '₹${trim((n / 100000).toStringAsFixed(2))}L';
  if (n >= 1000) return '₹${(n / 1000).toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '')}k';
  return '₹${n.round()}';
}

DateTime? parseDate(String? s) {
  if (s == null || s.isEmpty) return null;
  return DateTime.tryParse(s)?.toLocal();
}

/// Joins a backend `YYYY-MM-DD` date and an optional `HH:mm[:ss]` time.
DateTime? parseDateTime(String? date, [String? time]) {
  if (date == null || date.isEmpty) return null;
  if (time != null && time.isNotEmpty && !date.contains('T')) {
    final t = time.length == 5 ? '$time:00' : time;
    return DateTime.tryParse('${date}T$t') ?? parseDate(date);
  }
  return parseDate(date);
}

/// Formats a backend date string as `14 Dec` (falls back to the raw value).
String dstr(String? s, {bool year = false}) {
  final d = parseDate(s);
  return d == null ? (s ?? '') : dfmt(d, year: year);
}

String dfmt(DateTime d, {bool year = false}) => '${d.day} ${kMonths[d.month - 1]}${year ? ' ${d.year}' : ''}';

String tfmt(DateTime d) {
  var h = d.hour;
  final m = d.minute.toString().padLeft(2, '0');
  final ap = h >= 12 ? tr('PM') : tr('AM');
  h = h % 12 == 0 ? 12 : h % 12;
  return '$h:$m $ap';
}

String dtfmt(DateTime d) => '${dfmt(d)}, ${tfmt(d)}';

String ago(DateTime d, {DateTime? now}) {
  final s = (now ?? DateTime.now()).difference(d).inSeconds;
  if (s < 60) return tr('Just now');
  if (s < 3600) return tr('{0}m ago', [s ~/ 60]);
  if (s < 86400) return tr('{0}h ago', [s ~/ 3600]);
  if (s < 172800) return tr('Yesterday');
  if (s < 604800) return tr('{0}d ago', [s ~/ 86400]);
  return dfmt(d);
}

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  return parts.take(2).map((p) => p[0]).join().toUpperCase();
}

/// "1 bed", "3 beds" in the language of the app.
String plural(int n, String w) => tr(n == 1 ? '{0} $w' : '{0} ${w}s', [n]);

String fmtPhone(String v) {
  final d = v.replaceAll(RegExp(r'\D'), '');
  final s = d.length > 10 ? d.substring(d.length - 10) : d;
  return s.length > 5 ? '${s.substring(0, 5)} ${s.substring(5)}' : s;
}

/// Stable avatar colour index (`av-0`…`av-7`) from an id/name.
int avatarIndex(String key) {
  var h = 0;
  for (final c in key.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h % 8;
}

/// For text fields drawn inside our own containers: strips the app-wide
/// InputDecorationTheme (fill + outline used by older screens).
InputDecoration hmBare(InputDecoration d) => d.copyWith(
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      contentPadding: d.contentPadding ?? EdgeInsets.zero,
    );
