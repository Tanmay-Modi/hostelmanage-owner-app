import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'hm_core.dart';
import 'hm_widgets.dart';
import '../../core/l10n/l10n.dart';

// ─── Bottom sheet ──────────────────────────────────────────────────────────
/// `openSheet()` — scrim fades (300ms ease), sheet slides up (380ms spring),
/// radius 34 top, max 92% height, grab handle + header with a close button.
/// Drag the handle/header down >110px (or flick >0.6px/ms) to close.
Future<T?> showHmSheet<T>(BuildContext context, {String? title, required WidgetBuilder builder, bool scrollable = true}) {
  return Navigator.of(context, rootNavigator: true).push<T>(_HmSheetRoute<T>(title: title, builder: builder, scrollable: scrollable));
}

class _HmSheetRoute<T> extends PopupRoute<T> {
  _HmSheetRoute({this.title, required this.builder, required this.scrollable});
  final String? title;
  final WidgetBuilder builder;
  final bool scrollable;

  @override
  Color? get barrierColor => null; // drawn ourselves so it can fade with --overlay
  @override
  bool get barrierDismissible => true;
  @override
  String? get barrierLabel => tr('Close');
  @override
  Duration get transitionDuration => AppDurations.sheet;
  @override
  Duration get reverseTransitionDuration => AppDurations.sheet;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return _SheetFrame(route: this);
  }
}

class _SheetFrame extends StatefulWidget {
  const _SheetFrame({required this.route});
  final _HmSheetRoute route;
  @override
  State<_SheetFrame> createState() => _SheetFrameState();
}

class _SheetFrameState extends State<_SheetFrame> {
  double _drag = 0;
  bool _dragging = false;
  DateTime _t0 = DateTime.now();

  void _start(DragStartDetails d) {
    _dragging = true;
    _t0 = DateTime.now();
  }

  void _update(DragUpdateDetails d) => setState(() => _drag = math.max(0, _drag + d.delta.dy));

  void _end(DragEndDetails d) {
    _dragging = false;
    final ms = DateTime.now().difference(_t0).inMilliseconds.clamp(1, 100000);
    final v = _drag / ms;
    if (_drag > 110 || v > .6) {
      Navigator.of(context).pop();
    } else {
      setState(() => _drag = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final route = widget.route;
    final mq = MediaQuery.of(context);
    final sab = math.max(mq.padding.bottom, 10.0);
    final anim = route.animation!;
    final slide = CurvedAnimation(parent: anim, curve: kSpring, reverseCurve: kSpring.flipped);
    final fade = CurvedAnimation(parent: anim, curve: kEase);
    final wide = mq.size.width >= 760;
    final handle = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: _start,
      onVerticalDragUpdate: _update,
      onVerticalDragEnd: _end,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 4),
          child: Center(child: Container(width: 38, height: 5, decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(3)))),
        ),
        if (route.title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(children: [
              Expanded(child: Text(route.title!, style: hmText(19, w: 700, ls: -.015, color: c.text))),
              HmIconButton(icon: 'x', size: 34, iconSize: 18, sw: 2.2, filled: true, onTap: () => Navigator.of(context).pop(), semanticLabel: tr('Close')),
            ]),
          ),
      ]),
    );
    final body = Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, (wide ? 0 : sab) + 18 + mq.viewInsets.bottom),
      child: Builder(builder: route.builder),
    );
    final sheet = Material(
      type: MaterialType.transparency,
      child: Container(
        constraints: BoxConstraints(maxHeight: mq.size.height * .92, maxWidth: wide ? 560 : double.infinity),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: wide ? BorderRadius.circular(28) : const BorderRadius.vertical(top: Radius.circular(34)),
          boxShadow: c.sh3,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          handle,
          Flexible(child: route.scrollable ? SingleChildScrollView(physics: const ClampingScrollPhysics(), child: body) : body),
        ]),
      ),
    );
    return Stack(children: [
      Positioned.fill(
        child: GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          child: FadeTransition(opacity: fade, child: ColoredBox(color: c.overlay)),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(bottom: wide ? 24 : 0),
          child: AnimatedBuilder(
            animation: slide,
            child: sheet,
            builder: (ctx, child) => FractionalTranslation(
              translation: Offset(0, 1 - slide.value),
              child: AnimatedContainer(
                duration: _dragging ? Duration.zero : AppDurations.sheet,
                curve: kSpring,
                transform: Matrix4.translationValues(0, _drag, 0),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}

// ─── Dialog ────────────────────────────────────────────────────────────────
/// `confirmDlg()` — centred card (min(320, 86%)), radius 30, tile + title +
/// message + ghost/confirm buttons. 240ms spring scale .96→1, opacity.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? ok,
  String? cancel,
  Tone tone = Tone.red,
  String icon = 'alert',
  bool danger = true,
}) async {
  final r = await Navigator.of(context, rootNavigator: true).push<bool>(_HmDialogRoute(
    builder: (ctx) {
      final c = ctx.c;
      return Column(mainAxisSize: MainAxisSize.min, children: [
        HmTile(icon: icon, tone: tone, size: 52, iconSize: 24),
        Padding(padding: const EdgeInsets.fromLTRB(0, 10, 0, 6), child: Text(title, textAlign: TextAlign.center, style: hmText(18, w: 700, color: c.text))),
        Padding(padding: const EdgeInsets.only(bottom: 18), child: Text(message, textAlign: TextAlign.center, style: hmText(14.5, color: c.text2, height: 1.45))),
        Row(children: [
          Expanded(child: HmButton(label: cancel ?? tr('Cancel'), kind: BtnKind.ghost, size: BtnSize.md, block: true, onTap: () => Navigator.of(ctx).pop(false))),
          const SizedBox(width: 10),
          Expanded(child: HmButton(label: ok ?? tr('Confirm'), kind: danger ? BtnKind.dangerSolid : BtnKind.primary, size: BtnSize.md, block: true, onTap: () => Navigator.of(ctx).pop(true))),
        ]),
      ]);
    },
  ));
  return r ?? false;
}

class _HmDialogRoute extends PopupRoute<bool> {
  _HmDialogRoute({required this.builder});
  final WidgetBuilder builder;
  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => true;
  @override
  String? get barrierLabel => tr('Cancel');
  @override
  Duration get transitionDuration => AppDurations.dialog;

  @override
  Widget buildPage(BuildContext context, Animation<double> a, Animation<double> s) {
    final c = context.c;
    final w = math.min(320.0, MediaQuery.sizeOf(context).width * .86);
    final curved = CurvedAnimation(parent: a, curve: kSpring);
    final fade = CurvedAnimation(parent: a, curve: kEase);
    return Stack(children: [
      Positioned.fill(child: GestureDetector(onTap: () => Navigator.of(context).pop(false), child: FadeTransition(opacity: fade, child: ColoredBox(color: c.overlay)))),
      Center(
        child: AnimatedBuilder(
          animation: curved,
          builder: (_, child) => Opacity(
            opacity: curved.value.clamp(0, 1),
            child: FractionalTranslation(translation: Offset(0, .04 * (1 - curved.value)), child: Transform.scale(scale: .96 + .04 * curved.value, child: child)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: w,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(30), boxShadow: c.sh3),
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
    ]);
  }
}

// ─── Toast ─────────────────────────────────────────────────────────────────
enum ToastKind { success, info, error, warn }

/// `toast()` — dark pill at the top (sat+6), coloured icon dot; in 320ms
/// spring, hold 2.4s, out 220ms ease.
void showToast(BuildContext context, String msg, {ToastKind kind = ToastKind.success}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _ToastHost.of(overlay).add(msg, kind);
}

class _ToastHost {
  _ToastHost(this.overlay);
  final OverlayState overlay;
  static final Map<OverlayState, _ToastHost> _hosts = {};
  static _ToastHost of(OverlayState o) => _hosts.putIfAbsent(o, () => _ToastHost(o));

  final List<_ToastData> items = [];
  OverlayEntry? entry;

  void add(String msg, ToastKind kind) {
    final d = _ToastData(msg, kind, UniqueKey());
    items.add(d);
    entry ??= OverlayEntry(builder: (_) => _ToastColumn(host: this));
    if (!entry!.mounted) overlay.insert(entry!);
    entry!.markNeedsBuild();
  }

  void remove(_ToastData d) {
    items.remove(d);
    if (items.isEmpty) {
      entry?.remove();
      entry = null;
    } else {
      entry?.markNeedsBuild();
    }
  }
}

class _ToastData {
  _ToastData(this.msg, this.kind, this.key);
  final String msg;
  final ToastKind kind;
  final Key key;
}

class _ToastColumn extends StatelessWidget {
  const _ToastColumn({required this.host});
  final _ToastHost host;
  @override
  Widget build(BuildContext context) {
    final sat = math.max(MediaQuery.of(context).padding.top, 14.0);
    return Positioned(
      left: 16,
      right: 16,
      top: sat + 6,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final d in host.items) Padding(key: d.key, padding: const EdgeInsets.only(bottom: 8), child: _Toast(data: d, onDone: () => host.remove(d))),
      ]),
    );
  }
}

class _Toast extends StatefulWidget {
  const _Toast({required this.data, required this.onDone});
  final _ToastData data;
  final VoidCallback onDone;
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: AppDurations.toastIn)..forward();
  late final AnimationController _out = AnimationController(vsync: this, duration: AppDurations.toastOut);
  Timer? _t;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    final kind = widget.data.kind;
    final hold = AppDurations.toastHoldFor(widget.data.msg, important: kind == ToastKind.error || kind == ToastKind.warn);
    _t = Timer(hold, _dismiss);
  }

  Future<void> _dismiss() async {
    if (!mounted || _leaving) return;
    _leaving = true;
    _t?.cancel();
    await _out.forward();
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _t?.cancel();
    _in.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final (icon, col) = switch (widget.data.kind) {
      ToastKind.success => ('check', const Color(0xFF3FA36B)),
      ToastKind.info => ('info', const Color(0xFFBF4E1E)),
      ToastKind.error => ('alert', const Color(0xFFE0574D)),
      ToastKind.warn => ('alert', const Color(0xFFEFA43A)),
    };
    return AnimatedBuilder(
      animation: Listenable.merge([_in, _out]),
      builder: (_, child) {
        final i = kSpring.transform(_in.value);
        final o = kEase.transform(_out.value);
        return Opacity(
          opacity: (i * (1 - o)).clamp(0, 1),
          child: Transform.translate(offset: Offset(0, -16 * (1 - i) - 10 * o), child: Transform.scale(scale: .96 + .04 * i, child: child)),
        );
      },
      child: Semantics(
        liveRegion: true,
        button: true,
        hint: tr('Tap to dismiss'),
        child: GestureDetector(
        onTap: _dismiss,
        behavior: HitTestBehavior.opaque,
        child: Material(
        type: MaterialType.transparency,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 18, 10),
          decoration: BoxDecoration(color: c.toastBg, borderRadius: BorderRadius.circular(999), boxShadow: c.sh3),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 24, height: 24, decoration: BoxDecoration(color: col, shape: BoxShape.circle), alignment: Alignment.center, child: HmIcon(icon, size: 14, sw: 2.6, color: Colors.white)),
            const SizedBox(width: 10),
            Flexible(child: Text(widget.data.msg, style: hmText(14, w: 550, color: c.toastFg))),
          ]),
        ),
      ),
        ),
      ),
    );
  }
}

// ─── Success sheet ─────────────────────────────────────────────────────────
/// `successSheet()` — drawn check (circle 500ms @50ms, tick 350ms @400ms).
Future<void> showSuccessSheet(
  BuildContext context, {
  required String title,
  required String message,
  String? primary,
  VoidCallback? onPrimary,
  String? secondary,
  VoidCallback? onSecondary,
}) {
  return showHmSheet(context, builder: (ctx) {
    final c = ctx.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SuccessCheck(),
        Padding(padding: const EdgeInsets.fromLTRB(0, 14, 0, 6), child: Text(title, textAlign: TextAlign.center, style: hmText(21, w: 700, ls: -.02, color: c.text))),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 290), child: Text(message, textAlign: TextAlign.center, style: hmText(15, color: c.text2, height: 1.45))),
        const SizedBox(height: 20),
        HmButton(label: primary ?? tr('Done'), block: true, onTap: () {
          Navigator.of(ctx).pop();
          onPrimary?.call();
        }),
        if (secondary != null) ...[
          const SizedBox(height: 8),
          HmButton(label: secondary, kind: BtnKind.ghost, block: true, onTap: () {
            Navigator.of(ctx).pop();
            onSecondary?.call();
          }),
        ],
      ]),
    );
  });
}

class SuccessCheck extends StatefulWidget {
  const SuccessCheck({super.key, this.size = 84});
  final double size;
  @override
  State<SuccessCheck> createState() => _SuccessCheckState();
}

class _SuccessCheckState extends State<SuccessCheck> with SingleTickerProviderStateMixin {
  // total timeline 750ms: circle 50→550ms, tick 400→750ms
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 750))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = _c.value * 750;
        final circ = kEase.transform(((t - 50) / 500).clamp(0, 1));
        final tick = kEase.transform(((t - 400) / 350).clamp(0, 1));
        return CustomPaint(size: Size.square(widget.size), painter: _CheckPainter(circ, tick, c.successSoft, c.successFill));
      },
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.circ, this.tick, this.soft, this.fill);
  final double circ, tick;
  final Color soft, fill;
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 84;
    canvas.scale(s);
    // circle: fill shows immediately (CSS fill isn't animated), stroke draws from 3 o'clock
    canvas.drawCircle(const Offset(42, 42), 38, Paint()..color = soft);
    const dashTotal = 252.0;
    final circlePath = Path()..addOval(Rect.fromCircle(center: const Offset(42, 42), radius: 38));
    final m = circlePath.computeMetrics().first;
    final len = math.min(m.length, dashTotal * circ);
    canvas.drawPath(m.extractPath(0, len), Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = fill);
    final p = Path()
      ..moveTo(27, 43)
      ..relativeLineTo(10, 10)
      ..relativeLineTo(20, -22);
    final pm = p.computeMetrics().toList();
    var remain = 60.0 * tick;
    final tickPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = fill;
    final out = Path();
    for (final mm in pm) {
      final l = math.min(mm.length, remain);
      if (l > 0) out.addPath(mm.extractPath(0, l), Offset.zero);
      remain -= mm.length;
    }
    if (tick > 0) canvas.drawPath(out, tickPaint);
  }

  @override
  bool shouldRepaint(covariant _CheckPainter o) => o.circ != circ || o.tick != tick;
}
