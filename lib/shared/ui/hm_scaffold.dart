import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';
import 'hm_core.dart';
import 'hm_overlays.dart';
import 'hm_widgets.dart';
import '../../core/l10n/l10n.dart';

// ─── Page route ────────────────────────────────────────────────────────────
/// Prototype navigation transition:
///   push  — new screen `pushIn` translateX(100%→0) 340ms spring;
///           screen underneath `underOut` translateX(0→-28%) + brightness .96.
///   pop   — `pushOut` 300ms spring, underneath `underIn` -28%→0.
/// Plus an iOS edge swipe-back that drives the same animation by finger.
/// Android's system back simply pops (same reverse animation).
class HmPageRoute<T> extends PageRoute<T> {
  HmPageRoute({required this.builder, super.settings, this.hideTabBar = false, this.maintainState = true, super.fullscreenDialog});

  final WidgetBuilder builder;

  /// Screens with a sticky footer / modal screens hide the floating tab bar
  /// (`hideTab(def)` in the prototype).
  final bool hideTabBar;

  @override
  final bool maintainState;

  @override
  Duration get transitionDuration => AppDurations.pushIn;
  @override
  Duration get reverseTransitionDuration => AppDurations.pushOut;
  @override
  Color? get barrierColor => null;
  @override
  String? get barrierLabel => null;
  @override
  bool get opaque => true;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) => nextRoute is HmPageRoute || nextRoute is MaterialPageRoute;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return Semantics(scopesRoute: true, explicitChildNodes: true, child: builder(context));
  }

  bool get _gestureEnabled {
    if (isFirst || willHandlePopInternally || fullscreenDialog) return false;
    if (popDisposition == RoutePopDisposition.doNotPop) return false;
    if (animation!.status != AnimationStatus.completed) return false;
    if (secondaryAnimation!.status != AnimationStatus.dismissed) return false;
    if (navigator!.userGestureInProgress) return false;
    return true;
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final linear = navigator?.userGestureInProgress ?? false;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) return FadeTransition(opacity: animation, child: child);
    final primary = linear ? animation : CurvedAnimation(parent: animation, curve: kSpring, reverseCurve: kSpring.flipped);
    final secondary = linear ? secondaryAnimation : CurvedAnimation(parent: secondaryAnimation, curve: kSpring, reverseCurve: kSpring.flipped);
    final c = context.c;
    Widget page = AnimatedBuilder(
      animation: Listenable.merge([primary, secondary]),
      child: child,
      builder: (context, child) {
        final w = MediaQuery.sizeOf(context).width;
        final dx = (1 - primary.value) * w - secondary.value * .28 * w;
        final dim = secondary.value * .04; // brightness(.96)
        Widget r = Transform.translate(offset: Offset(dx, 0), child: child);
        if (dim > 0) {
          r = ColorFiltered(
            colorFilter: ColorFilter.matrix(<double>[
              1 - dim, 0, 0, 0, 0, //
              0, 1 - dim, 0, 0, 0,
              0, 0, 1 - dim, 0, 0,
              0, 0, 0, 1, 0,
            ]),
            child: r,
          );
        }
        // Background behind the screen so the under-screen never shows through.
        return ColoredBox(color: primary.value < 1 ? Colors.transparent : c.bg, child: r);
      },
    );
    final platform = Theme.of(context).platform;
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      page = _EdgeBackGesture(
        enabled: () => _gestureEnabled,
        onStart: () => _HmBackController(navigator!, controller!),
        child: page,
      );
    }
    return page;
  }
}

/// Global swap: every screen pushed with [HmPageRoute] gets the prototype
/// transition; legacy `MaterialPageRoute` calls are replaced by this.
Route<T> hmRoute<T>(Widget page, {bool hideTabBar = false, RouteSettings? settings}) =>
    HmPageRoute<T>(builder: (_) => page, hideTabBar: hideTabBar, settings: settings);

class _HmBackController {
  _HmBackController(this.navigator, this.controller) {
    navigator.didStartUserGesture();
  }
  final NavigatorState navigator;
  final AnimationController controller;

  void drag(double delta) => controller.value -= delta;

  void end(double velocity) {
    // Same thresholds as Cupertino: fling >1 screen/s or past half.
    final animateForward = velocity.abs() >= 1.0 ? velocity <= 0 : controller.value > .5;
    if (animateForward) {
      controller.animateTo(1, duration: Duration(milliseconds: (AppDurations.pushIn.inMilliseconds * (1 - controller.value)).round().clamp(80, 340)), curve: kSpring);
    } else {
      navigator.pop();
      if (controller.isAnimating) {
        controller.animateBack(0, duration: Duration(milliseconds: (AppDurations.pushOut.inMilliseconds * controller.value).round().clamp(80, 300)), curve: kSpring);
      }
    }
    if (controller.isAnimating) {
      late AnimationStatusListener l;
      l = (s) {
        navigator.didStopUserGesture();
        controller.removeStatusListener(l);
      };
      controller.addStatusListener(l);
    } else {
      navigator.didStopUserGesture();
    }
  }
}

class _EdgeBackGesture extends StatefulWidget {
  const _EdgeBackGesture({required this.enabled, required this.onStart, required this.child});
  final bool Function() enabled;
  final _HmBackController Function() onStart;
  final Widget child;
  @override
  State<_EdgeBackGesture> createState() => _EdgeBackGestureState();
}

class _EdgeBackGestureState extends State<_EdgeBackGesture> {
  _HmBackController? _c;
  late HorizontalDragGestureRecognizer _rec;

  @override
  void initState() {
    super.initState();
    _rec = HorizontalDragGestureRecognizer(debugOwner: this)
      ..onStart = (_) {
        _c = widget.onStart();
      }
      ..onUpdate = (d) {
        _c?.drag(d.primaryDelta! / context.size!.width);
      }
      ..onEnd = (d) {
        _c?.end(d.velocity.pixelsPerSecond.dx / context.size!.width);
        _c = null;
      }
      ..onCancel = () {
        _c?.end(0);
        _c = null;
      };
  }

  @override
  void dispose() {
    _rec.dispose();
    if (_c != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _c?.navigator.didStopUserGesture());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final edge = math.max(20.0, MediaQuery.paddingOf(context).left);
    return Stack(fit: StackFit.passthrough, children: [
      widget.child,
      PositionedDirectional(
        start: 0,
        width: edge,
        top: 0,
        bottom: 0,
        child: Listener(
          onPointerDown: (e) {
            if (widget.enabled()) _rec.addPointer(e);
          },
          behavior: HitTestBehavior.translucent,
        ),
      ),
    ]);
  }
}

// ─── Tab-bar scope ─────────────────────────────────────────────────────────
/// Provided by the shell; tells screens whether the floating tab bar is
/// overlaying them (so they add `sab + 96` bottom padding).
class HmTabBarScope extends InheritedWidget {
  const HmTabBarScope({super.key, required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<HmTabBarScope>() != null;
  @override
  bool updateShouldNotify(HmTabBarScope oldWidget) => false;
}

/// Re-tapping the active tab at its root scrolls that screen to the top.
final ValueNotifier<int> hmTabReselect = ValueNotifier<int>(0);

// ─── Screen scaffold ───────────────────────────────────────────────────────
/// The prototype's `shellHTML()` — transparent top bar that turns solid
/// (bg 92% + blur 14 + hairline) once scrolled past 44px (6px without a large
/// title), optional large title + subtitle, optional sticky footer, optional
/// pull-to-refresh, and the right bottom padding for the tab bar.
class HmScreen extends StatefulWidget {
  const HmScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.large = true,
    this.flush = false,
    this.left,
    this.right = const [],
    this.children = const [],
    this.slivers,
    this.sticky,
    this.onRefresh,
    this.modal = false,
    this.backLabel,
    this.showBack,
    this.controller,
    this.hideTabBar = false,
    this.overlay,
    this.header,
    this.onBack,
  });

  final String title;
  final Widget? subtitle;
  final bool large;
  final bool flush;
  final Widget? left;
  final List<Widget> right;
  final List<Widget> children;
  final List<Widget>? slivers;
  final Widget? sticky;
  final Future<void> Function()? onRefresh;
  final bool modal;
  final String? backLabel;
  final bool? showBack;
  final ScrollController? controller;
  final bool hideTabBar;
  final Widget? overlay;

  /// Content placed above the large title (e.g. dashboard header replaces it).
  final Widget? header;

  /// Overrides the back button (e.g. a multi-step form going back a step).
  final VoidCallback? onBack;

  @override
  State<HmScreen> createState() => _HmScreenState();
}

class _HmScreenState extends State<HmScreen> {
  late ScrollController _sc = widget.controller ?? ScrollController();
  bool _solid = false;

  // pull to refresh
  double? _y0;
  double _dy = 0;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _sc.addListener(_onScroll);
    hmTabReselect.addListener(_toTop);
  }

  void _toTop() {
    final r = ModalRoute.of(context);
    if (r == null || !r.isFirst || !r.isCurrent || !_sc.hasClients) return;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _sc.jumpTo(0);
    } else {
      _sc.animateTo(0, duration: const Duration(milliseconds: 400), curve: kEase);
    }
  }

  @override
  void didUpdateWidget(HmScreen old) {
    super.didUpdateWidget(old);
    if (widget.controller != null && widget.controller != _sc) {
      _sc.removeListener(_onScroll);
      _sc = widget.controller!;
      _sc.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    hmTabReselect.removeListener(_toTop);
    _sc.removeListener(_onScroll);
    if (widget.controller == null) _sc.dispose();
    super.dispose();
  }

  void _onScroll() {
    final th = widget.large ? 44.0 : 6.0;
    final s = _sc.hasClients && _sc.offset > th;
    if (s != _solid) setState(() => _solid = s);
  }

  void _down(PointerDownEvent e) {
    if (widget.onRefresh == null || _refreshing) return;
    if (!_sc.hasClients || _sc.offset <= 0) {
      _y0 = e.position.dy;
      _dy = 0;
    }
  }

  void _move(PointerMoveEvent e) {
    if (_y0 == null) return;
    final d = math.max(0.0, e.position.dy - _y0!);
    if (d != _dy) setState(() => _dy = d);
  }

  Future<void> _up([PointerEvent? _]) async {
    if (_y0 == null) return;
    _y0 = null;
    if (_dy > 80) {
      setState(() => _refreshing = true);
      var ok = true;
      try {
        await Future.wait([widget.onRefresh!(), Future.delayed(const Duration(milliseconds: 800))]);
      } catch (_) {
        ok = false;
      }
      if (!mounted) return;
      setState(() {
        _refreshing = false;
        _dy = 0;
      });
      showToast(context, ok ? tr('Updated just now') : tr('Couldn’t refresh — try again'), kind: ok ? ToastKind.info : ToastKind.error);
    } else {
      setState(() => _dy = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final mq = MediaQuery.of(context);
    final sat = math.max(mq.padding.top, 14.0); // --sat: max(env(safe-area-inset-top), 14px)
    final sab = mq.padding.bottom;
    final route = ModalRoute.of(context);
    final canPop = widget.showBack ?? (route?.canPop ?? false);
    final hasTab = HmTabBarScope.of(context) && widget.sticky == null && !widget.modal && !widget.hideTabBar;
    final bottomPad = widget.sticky != null ? sab + 104 : (hasTab ? sab + 96 : sab + 24);
    // A root tab screen (large title, no back button) has nothing on the left
    // of the top bar, so its title starts right under the status bar, level
    // with the bar's action buttons, instead of a full empty bar row below
    // them. Screens with a back button keep the title under the bar.
    final rootLarge = widget.large && widget.left == null && !canPop && !widget.modal;
    final topPad = (!widget.large && widget.flush) || rootLarge ? sat + 8 : sat + 52;

    final content = <Widget>[
      if (widget.header != null) widget.header!,
      if (widget.large) ...[
        Padding(
          // Root tab pages (Tenants, Payments, More…) get a normal 16px gap
          // between the heading block and the first content.
          padding: EdgeInsets.fromLTRB(4, 4, 4, widget.subtitle == null && rootLarge ? 16 : 2),
          child: Text(widget.title, style: T.largeTitle(context)),
        ),
        if (widget.subtitle != null)
          Padding(
            padding: EdgeInsets.fromLTRB(4, 0, 4, rootLarge ? 20 : 16),
            child: DefaultTextStyle.merge(style: hmText(14, color: c.text2), child: widget.subtitle!),
          ),
      ],
      ...widget.children,
    ];

    Widget centered(Widget w) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: w));

    final scroll = CustomScrollView(
      controller: _sc,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, topPad, 16, widget.slivers == null ? bottomPad : 0),
          sliver: SliverToBoxAdapter(
            child: centered(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: content)),
          ),
        ),
        if (widget.slivers != null) ...[
          for (final s in widget.slivers!) SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 16), sliver: SliverCrossAxisConstrained(maxCrossAxisExtent: 760, child: s)),
          SliverPadding(padding: EdgeInsets.only(bottom: bottomPad)),
        ],
      ],
    );

    // Top bar
    final topbar = Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: _TopBar(
        solid: _solid,
        height: sat + 48,
        sat: sat,
        title: widget.title,
        left: widget.left ?? (canPop || widget.modal ? HmBackButton(label: widget.backLabel, modal: widget.modal, onTap: widget.onBack) : null),
        right: widget.right,
      ),
    );

    // Pull-to-refresh indicator
    Widget? ptr;
    if (widget.onRefresh != null) {
      final p = math.min(1.0, _dy / 80);
      final opacity = _refreshing ? 1.0 : (_dy > 4 ? p : 0.0);
      final ty = _refreshing ? 40.0 : (_dy > 4 ? math.min(_dy, 90.0) - 30 : -30.0);
      final sc = _refreshing ? 1.0 : (_dy > 4 ? .6 + .4 * p : .6);
      ptr = Positioned(
        top: sat + 56,
        left: 0,
        right: 0,
        child: IgnorePointer(
          child: Center(
            child: Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(0, ty),
                child: Transform.scale(
                  scale: sc,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: c.card, shape: BoxShape.circle, boxShadow: c.sh2),
                    alignment: Alignment.center,
                    child: _refreshing
                        ? const _Spin(child: _PtrIcon())
                        : Transform.rotate(angle: _dy * 3 * math.pi / 180, child: const _PtrIcon()),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final scaffold = Scaffold(
      backgroundColor: c.bg,
      resizeToAvoidBottomInset: widget.sticky != null,
      body: Stack(children: [
        Positioned.fill(
          child: Listener(
            onPointerDown: _down,
            onPointerMove: _move,
            onPointerUp: _up,
            onPointerCancel: _up,
            child: ScrollConfiguration(behavior: const _NoGlow(), child: scroll),
          ),
        ),
        topbar,
        if (ptr != null) ptr,
        if (widget.sticky != null) Positioned(left: 0, right: 0, bottom: 0, child: StickyFoot(child: widget.sticky!)),
        if (widget.overlay != null) widget.overlay!,
      ]),
    );
    if (widget.onBack == null) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onBack!();
      },
      child: scaffold,
    );
  }
}

class _PtrIcon extends StatelessWidget {
  const _PtrIcon();
  @override
  Widget build(BuildContext context) => HmIcon('refresh', size: 18, sw: 2.2, color: context.c.primary);
}

class _Spin extends StatefulWidget {
  const _Spin({required this.child});
  final Widget child;
  @override
  State<_Spin> createState() => _SpinState();
}

class _SpinState extends State<_Spin> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(turns: _c, child: widget.child);
}

class _NoGlow extends ScrollBehavior {
  const _NoGlow();
  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;
  @override
  Widget buildScrollbar(BuildContext context, Widget child, ScrollableDetails details) => child; // scrollbar-width:none
}

/// Clamp a sliver's cross axis to `max-width:760px` (`.content`).
class SliverCrossAxisConstrained extends StatelessWidget {
  const SliverCrossAxisConstrained({super.key, required this.maxCrossAxisExtent, required this.child});
  final double maxCrossAxisExtent;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(builder: (context, constraints) {
      final extra = math.max(0.0, constraints.crossAxisExtent - maxCrossAxisExtent);
      return SliverPadding(padding: EdgeInsets.symmetric(horizontal: extra / 2), sliver: child);
    });
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.solid, required this.height, required this.sat, required this.title, this.left, this.right = const []});
  final bool solid;
  final double height, sat;
  final String title;
  final Widget? left;
  final List<Widget> right;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final bar = AnimatedContainer(
      duration: AppDurations.topbar,
      height: height,
      padding: EdgeInsets.fromLTRB(8, sat, 8, 0),
      decoration: BoxDecoration(
        color: solid ? c.bg.withValues(alpha: .92) : c.bg.withValues(alpha: 0),
        boxShadow: [BoxShadow(color: solid ? c.hair : c.hair.withValues(alpha: 0), offset: const Offset(0, 1))],
      ),
      child: Stack(alignment: Alignment.center, children: [
        Positioned(
          left: 56,
          right: 56,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: solid ? 1 : 0,
              duration: AppDurations.topbar,
              curve: kEase,
              child: AnimatedSlide(
                offset: solid ? Offset.zero : const Offset(0, 4 / 22),
                duration: AppDurations.topbar,
                curve: kEase,
                child: Text(title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(16, w: 650, color: c.text)),
              ),
            ),
          ),
        ),
        Row(children: [
          if (left != null) left!,
          const Spacer(),
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < right.length; i++) ...[if (i > 0) const SizedBox(width: 2), right[i]],
          ]),
        ]),
      ]),
    );
    // backdrop-filter: saturate(1.6) blur(14px) — only while solid.
    final clipped = ClipRect(
      child: solid
          ? BackdropFilter(filter: hmGlassFilter(blur: 14, saturate: 1.6), child: bar)
          : bar,
    );
    // The bar's BoxDecoration absorbs taps over its whole area even while
    // transparent. A bar with no buttons that isn't showing must let taps
    // through to the content under it (the dashboard's search/bell sit there).
    return IgnorePointer(ignoring: !solid && left == null && right.isEmpty, child: clipped);
  }
}

/// CSS `saturate(s)` colour matrix.
ui.ColorFilter _saturate(double s) {
  final r = .213 * (1 - s), g = .715 * (1 - s), b = .072 * (1 - s);
  return ui.ColorFilter.matrix(<double>[
    r + s, g, b, 0, 0, //
    r, g + s, b, 0, 0,
    r, g, b + s, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

/// CSS `backdrop-filter: saturate(s) blur(r)` — CSS blur radius is the
/// Gaussian standard deviation, i.e. Flutter's sigma.
ui.ImageFilter hmGlassFilter({double blur = 18, double saturate = 1.8}) =>
    ui.ImageFilter.compose(outer: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur), inner: _saturate(saturate));

/// CSS `filter: blur(r)`.
ui.ImageFilter hmBlur(double r) => ui.ImageFilter.blur(sigmaX: r, sigmaY: r, tileMode: TileMode.decal);

/// `.sticky-foot` — padding 12/16/(sab+12), gradient bg 70% → transparent.
class StickyFoot extends StatelessWidget {
  const StickyFoot({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final sab = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, sab + 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [c.bg, c.bg, c.bg.withValues(alpha: 0)],
          stops: const [0, .7, 1],
        ),
      ),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: child)),
    );
  }
}

// ─── Swipe row ─────────────────────────────────────────────────────────────
class SwipeAction {
  const SwipeAction({required this.icon, required this.label, required this.color, required this.onTap});
  final String icon, label;
  final Color color;
  final VoidCallback onTap;

  static const blue = Color(0xFF2F6690);
  static const amber = Color(0xFFC9771C);
  static const green = Color(0xFF2E8A57);
  static const red = Color(0xFFC2362B);
  static const slate = Color(0xFF7A685B);
}

/// Only one swipe row is open at a time (`closeSwipes(except)`).
final ValueNotifier<Object?> _openSwipe = ValueNotifier<Object?>(null);
void closeSwipes() => _openSwipe.value = null;

/// `.swipe` — 76px action buttons revealed by dragging the row left.
class SwipeRow extends StatefulWidget {
  const SwipeRow({super.key, required this.child, required this.actions});
  final Widget child;
  final List<SwipeAction> actions;
  @override
  State<SwipeRow> createState() => _SwipeRowState();
}

class _SwipeRowState extends State<SwipeRow> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  double _dx = 0;
  bool _dragging = false;
  double _from = 0, _to = 0;

  double get _aw => 76.0 * widget.actions.length;

  @override
  void initState() {
    super.initState();
    _a.addListener(() => setState(() => _dx = _from + (_to - _from) * kSpring.transform(_a.value)));
    _openSwipe.addListener(_onGlobal);
  }

  void _onGlobal() {
    if (_openSwipe.value != this && _dx != 0 && !_dragging) _animTo(0);
  }

  @override
  void dispose() {
    _openSwipe.removeListener(_onGlobal);
    _a.dispose();
    super.dispose();
  }

  void _animTo(double v) {
    _from = _dx;
    _to = v;
    _a.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ClipRect(
      child: ColoredBox(
        color: c.card,
        child: Stack(children: [
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            child: Row(children: [
              for (final a in widget.actions)
                GestureDetector(
                  onTap: () {
                    _animTo(0);
                    a.onTap();
                  },
                  child: Container(
                    width: 76,
                    color: a.color,
                    alignment: Alignment.center,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      HmIcon(a.icon, size: 20, color: Colors.white),
                      const SizedBox(height: 4),
                      Text(a.label, style: hmText(11.5, w: 600, color: Colors.white)),
                    ]),
                  ),
                ),
            ]),
          ),
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: (_) {
              _a.stop();
              _dragging = true;
            },
            onHorizontalDragUpdate: (d) => setState(() => _dx = (_dx + d.delta.dx).clamp(-_aw - 20, 0)),
            onHorizontalDragEnd: (d) {
              _dragging = false;
              final open = _dx < -_aw / 2;
              _animTo(open ? -_aw : 0);
              if (open) _openSwipe.value = this;
            },
            child: Transform.translate(
              offset: Offset(_dx, 0),
              child: ColoredBox(color: c.card, child: AbsorbPointer(absorbing: _dx != 0 && !_dragging, child: widget.child)),
            ),
          ),
          if (_dx != 0 && !_dragging)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              right: -_dx,
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _animTo(0)),
            ),
        ]),
      ),
    );
  }
}

// ─── Misc helpers ──────────────────────────────────────────────────────────
/// Runs [f] and shows a toast for an error, returning success.
Future<bool> runGuarded(BuildContext context, Future<void> Function() f, {String? success, String? failure}) async {
  try {
    await f();
    if (success != null && context.mounted) showToast(context, success);
    return true;
  } catch (e) {
    if (context.mounted) showToast(context, failure ?? friendlyError(e), kind: ToastKind.error);
    return false;
  }
}

String friendlyError(Object e) {
  if (e is ApiException) return e.displayMessage;
  // Never show a raw exception (type names, stack details) to the user: log it
  // for developers and show a plain message instead.
  if (kDebugMode) debugPrint('HM error: $e');
  if (e is TimeoutException) return tr('This is taking longer than expected. Please try again.');
  return tr('Something went wrong. Please try again.');
}

/// Wraps a future so `unawaited` lint is satisfied where fire-and-forget is intended.
void fire(Future<void> f) => unawaited(f);

/// `push(name)` — prototype push onto the current tab's stack. Pass
/// `form: true` for screens with a sticky footer (they hide the tab bar).
Future<T?> hmPush<T>(BuildContext context, Widget page, {bool form = false}) =>
    Navigator.of(context).push<T>(HmPageRoute<T>(builder: (_) => page, hideTabBar: form));

