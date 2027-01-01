import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/push_notification_service.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../more/screens/more_screen.dart';
import '../../complaints/screens/complaints_screen.dart';
import '../../gate_pass/screens/gate_passes_screen.dart';
import '../../payments/screens/payments_screen.dart';
import '../../payments/widgets/payment_flows.dart';
import '../../rooms/screens/rooms_screen.dart';
import '../../tenants/screens/tenants_screen.dart';
import '../../../core/l10n/l10n.dart';

class _TabDef {
  const _TabDef(this.label, this.icon, this.root);
  final String label;
  final String icon;
  final Widget Function() root;
}

List<_TabDef> get _tabs => <_TabDef>[
  _TabDef(tr('Home'), 'home', () => const DashboardScreen()),
  _TabDef(tr('Rooms'), 'door', () => const RoomsScreen()),
  _TabDef(tr('Payments'), 'wallet', () => const PaymentsScreen()),
  _TabDef(tr('More'), 'grid', () => const MoreScreen()),
];

/// Lets any screen switch tabs (`go(name)` in the prototype), e.g. the
/// dashboard's "See all" links or a notification that opens Payments.
class HmShell {
  HmShell._();
  static final ValueNotifier<int> tab = ValueNotifier<int>(0);
  static ValueNotifier<int> get reselect => hmTabReselect;
  static void go(int index) => tab.value = index;
  static const home = 0, rooms = 1, payments = 2, more = 3;
}

/// Prototype app shell: one navigation stack for the current tab (switching
/// tabs resets it, like `switchTab()`), with the bottom bar on top.
class OwnerShell extends ConsumerStatefulWidget {
  const OwnerShell({super.key});

  @override
  ConsumerState<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends ConsumerState<OwnerShell> {
  int _index = 0;
  int _gen = 0; // forces a fresh navigator when a tab is re-entered
  // Re-created on every tab switch: a GlobalKey keeps its State when the
  // widget moves to a new parent, so reusing one key would keep the old
  // tab's Navigator (and its routes) instead of building the new tab's root.
  var _navKey = GlobalKey<NavigatorState>();
  final _hidden = ValueNotifier<bool>(false);
  late final _observer = _TopRouteObserver(_hidden);

  @override
  void initState() {
    super.initState();
    HmShell.tab.value = 0;
    HmShell.tab.addListener(_onExternalTab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) PushNotificationService.onHomeShown();
    });
  }

  @override
  void dispose() {
    HmShell.tab.removeListener(_onExternalTab);
    _hidden.dispose();
    super.dispose();
  }

  void _onExternalTab() {
    if (HmShell.tab.value != _index) _switch(HmShell.tab.value, force: true);
  }

  void _switch(int i, {bool force = false}) {
    if (i == HmShell.rooms) {
      ref.invalidate(roomsProvider);
      ref.invalidate(bedsProvider);
      ref.invalidate(availableBedsProvider);
    }
    closeSwipes();
    final nav = _navKey.currentState;
    if (!force && i == _index) {
      if (nav != null && nav.canPop()) {
        nav.popUntil((r) => r.isFirst);
      } else {
        HmShell.reselect.value++; // scroll to top
      }
      return;
    }
    setState(() {
      _index = i;
      _gen++;
      _navKey = GlobalKey<NavigatorState>();
      _hidden.value = false;
    });
    HmShell.tab.value = i;
  }

  @override
  Widget build(BuildContext context) {
    final t = _tabs[_index];
    return NavigatorPopHandler(
      onPopWithResult: (_) => _navKey.currentState?.maybePop(),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Positioned.fill(
              child: HmTabBarScope(
                child: _TabFade(
                  key: ValueKey('tab-$_index-$_gen'),
                  child: Navigator(
                    key: _navKey,
                    observers: [_observer],
                    onGenerateInitialRoutes: (_, __) => [
                      HmPageRoute(
                        builder: (_) => t.root(),
                        settings: RouteSettings(name: 'tab/${t.label}'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _hidden,
              builder: (context, hidden, _) => _BottomBar(index: _index, hidden: hidden, moreBadge: _opsCount(), createOpen: _createOpen, onTap: _switch, onCreate: _openCreate),
            ),
          ],
        ),
      ),
    );
  }

  bool _createOpen = false;

  /// The + button's "Create new" sheet. Each tile closes the sheet, then
  /// runs an existing flow on the current tab's navigator.
  Future<void> _openCreate() async {
    final navCtx = _navKey.currentContext;
    if (navCtx == null || _createOpen) return;
    closeSwipes();
    setState(() => _createOpen = true);
    void Function(BuildContext)? picked;
    await showHmSheet<void>(
      navCtx,
      title: tr('Create new'),
      builder: (ctx) => _CreateGrid(
        onPick: (action) {
          picked = action;
          Navigator.of(ctx).pop();
        },
      ),
    );
    if (!mounted) return;
    setState(() => _createOpen = false);
    final ctx = _navKey.currentContext;
    if (picked != null && ctx != null && ctx.mounted) picked!(ctx);
  }

  /// More badge = pending gate passes + open complaints (prototype `updateTabbar`).
  int _opsCount() {
    final gp = ref.watch(gatePassesProvider).valueOrNull ?? const [];
    final cs = ref.watch(complaintsProvider).valueOrNull ?? const [];
    return gp.where((g) => g.status == 'pending').length + cs.where((c) => c.status == 'open').length;
  }
}

/// `.screen.fade` — the root of a freshly selected tab fades up 6px (220ms).
class _TabFade extends StatefulWidget {
  const _TabFade({super.key, required this.child});
  final Widget child;
  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: AppDurations.fadeIn)..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.ease);
    return AnimatedBuilder(
      animation: a,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: a.value,
        child: Transform.translate(offset: Offset(0, 6 * (1 - a.value)), child: child),
      ),
    );
  }
}

class _TopRouteObserver extends NavigatorObserver {
  _TopRouteObserver(this.hidden);
  final ValueNotifier<bool> hidden;
  void _set(Route<dynamic>? top) {
    final h = top is HmPageRoute && (top.hideTabBar || top.fullscreenDialog);
    WidgetsBinding.instance.addPostFrameCallback((_) => hidden.value = h);
  }

  @override
  void didPush(Route route, Route? previousRoute) {
    if (route is PageRoute) _set(route);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    if (route is PageRoute) _set(previousRoute);
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    if (route is PageRoute) _set(previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) => _set(newRoute);
}

/// Bottom bar: full width, white (dark #211913), 26px top corners, 1px top
/// border, soft upward shadow, 64px + safe area. Five equal slots: Home,
/// Tenants, raised + (Create new), Payments, More.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.hidden, required this.moreBadge, required this.createOpen, required this.onTap, required this.onCreate});
  final int index;
  final bool hidden;
  final int moreBadge;
  final bool createOpen;
  final ValueChanged<int> onTap;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final dark = context.c.isDark;
    final mq = MediaQuery.of(context);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final narrow = mq.size.width < 360;
    final barBg = dark ? const Color(0xFF211913) : Colors.white;
    final sab = mq.padding.bottom;

    Widget tab(int i) => Expanded(
      child: _TabItem(
        label: _tabs[i].label,
        icon: _tabs[i].icon,
        on: i == index,
        badge: i == HmShell.more ? moreBadge : 0,
        badgeRing: barBg,
        fontSize: narrow ? 10 : 11,
        reduce: reduce,
        onTap: () => onTap(i),
      ),
    );

    final bar = Container(
      height: 64 + sab,
      padding: EdgeInsets.only(bottom: sab),
      decoration: BoxDecoration(
        color: barBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: dark ? const Color(0xFF3B2F26) : const Color(0xFFEBDFD2))),
        boxShadow: const [BoxShadow(color: Color.fromRGBO(0x6E, 0x41, 0x1E, .28), offset: Offset(0, -12), blurRadius: 30)],
      ),
      child: Row(
        children: [
          tab(HmShell.home),
          tab(HmShell.rooms),
          // The slot under the raised button opens the sheet too.
          Expanded(
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onCreate),
          ),
          tab(HmShell.payments),
          tab(HmShell.more),
        ],
      ),
    );
    // The + button rises 24px (+6px ring) above the bar; the strip above the
    // bar stays tap-through everywhere else (a Stack hit-tests only children).
    const rise = 30.0;
    final withButton = SizedBox(
      height: 64 + sab + rise,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 0, right: 0, bottom: 0, child: bar),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: _CreateButton(open: createOpen, ring: barBg, reduce: reduce, onTap: onCreate),
            ),
          ),
        ],
      ),
    );

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: IgnorePointer(
        ignoring: hidden,
        child: AnimatedSlide(
          offset: hidden ? const Offset(0, 1.5) : Offset.zero,
          duration: reduce ? Duration.zero : AppDurations.tabbarHide,
          curve: kSpring,
          child: AnimatedOpacity(
            opacity: hidden ? 0 : 1,
            duration: reduce ? Duration.zero : AppDurations.tabbarHide,
            child: Semantics(container: true, label: tr('Main navigation'), child: withButton),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatefulWidget {
  const _TabItem({required this.label, required this.icon, required this.on, required this.badge, required this.badgeRing, required this.fontSize, required this.reduce, required this.onTap});
  final String label, icon;
  final bool on;
  final int badge;
  final Color badgeRing;
  final double fontSize;
  final bool reduce;
  final VoidCallback onTap;
  @override
  State<_TabItem> createState() => _TabItemState();
}

class _TabItemState extends State<_TabItem> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final dark = context.c.isDark;
    final color = widget.on ? (dark ? const Color(0xFFF2956A) : const Color(0xFFB4461A)) : (dark ? const Color(0xFFA08E80) : const Color(0xFF8C7A6C));
    final d = widget.reduce ? Duration.zero : const Duration(milliseconds: 200);
    final scale = _down && !widget.reduce ? .86 : 1.0;
    final dy = widget.on ? -1.0 : 0.0;
    final icon = AnimatedContainer(
      duration: d,
      curve: kSpring,
      transformAlignment: Alignment.center,
      transform: Matrix4.translationValues(0, dy, 0)..scaleByDouble(scale, scale, 1, 1),
      child: HmIcon(widget.icon, size: 24, sw: 1.9, color: color),
    );
    return Semantics(
      button: true,
      selected: widget.on,
      label: widget.badge > 0 ? tr('{0}, {1} pending', [widget.label, widget.badge]) : widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Active indicator: 26×3 line at the very top, grows from the centre.
            Positioned(
              top: 0,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: widget.on ? 1 : 0),
                duration: widget.reduce ? Duration.zero : const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                builder: (_, v, __) => Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.diagonal3Values(v.clamp(0, 1.2), 1, 1),
                  child: Container(
                    width: 26,
                    height: 3,
                    decoration: const BoxDecoration(
                      color: Color(0xFFBF4E1E),
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(3)),
                    ),
                  ),
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    icon,
                    if (widget.badge > 0)
                      Positioned(
                        top: -7,
                        left: 14,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 21, minHeight: 21),
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0574D),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: widget.badgeRing, width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Text('${widget.badge}', style: hmText(10, w: 700, color: Colors.white, height: 1)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: hmText(widget.fontSize, w: 700, color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Raised 62px + button: top 24px above the bar, gradient fill, 6px ring in
/// the bar colour, turns into × (45°) while the Create sheet is open.
class _CreateButton extends StatefulWidget {
  const _CreateButton({required this.open, required this.ring, required this.reduce, required this.onTap});
  final bool open;
  final Color ring;
  final bool reduce;
  final VoidCallback onTap;
  @override
  State<_CreateButton> createState() => _CreateButtonState();
}

class _CreateButtonState extends State<_CreateButton> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    const d = 62.0, ring = 6.0;
    final dur = widget.reduce ? Duration.zero : const Duration(milliseconds: 300);
    final circle = Container(
      width: d,
      height: d,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFDE6C33), Color(0xFFBF4E1E), Color(0xFFAA4217)], stops: [0, .6, 1]),
        boxShadow: [BoxShadow(color: Color.fromRGBO(0xB0, 0x44, 0x18, .75), offset: Offset(0, 14), blurRadius: 24, spreadRadius: -8)],
      ),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: .3))),
      ),
      alignment: Alignment.center,
      child: AnimatedRotation(
        turns: widget.open && !widget.reduce ? .125 : 0,
        duration: dur,
        curve: kSpring,
        child: const HmIcon('plus', size: 28, sw: 2.4, color: Colors.white),
      ),
    );
    return Semantics(
      button: true,
      label: tr('Create new'),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down && !widget.reduce ? .92 : 1,
          duration: widget.reduce ? Duration.zero : const Duration(milliseconds: 150),
          child: Container(
            padding: const EdgeInsets.all(ring),
            decoration: BoxDecoration(color: widget.ring, shape: BoxShape.circle),
            child: circle,
          ),
        ),
      ),
    );
  }
}

/// "Create new" sheet: 3×2 grid of shortcut tiles to existing flows.
class _CreateGrid extends ConsumerWidget {
  const _CreateGrid({required this.onPick});
  final ValueChanged<void Function(BuildContext)> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = context.c.isDark;
    // (icon, label, light tile, light icon, dark tile, dark icon, action)
    final tiles = <(String, String, int, int, int, int, void Function(BuildContext)?)>[
      ('userPlus', tr('Add tenant'), 0xFFFFE9DA, 0xFFB4461A, 0xFF3A251A, 0xFFF2956A, (c) => addTenantFlow(c)),
      ('rupee', tr('Record payment'), 0xFFE3F4EA, 0xFF1E7149, 0xFF1C3326, 0xFF6FCF97, (c) => recordPaymentFlow(c)),
      ('qr', tr('Gate pass'), 0xFFF1E9F6, 0xFF7F3F70, 0xFF30233A, 0xFFC98BBD, (c) => hmPush(c, const GatePassesScreen())),
      ('wrench', tr('Complaint'), 0xFFE6F0F7, 0xFF2F6690, 0xFF1B2C38, 0xFF7DB3DB, (c) => hmPush(c, const ComplaintsScreen())),
      ('door', tr('Add room'), 0xFFFFF3D6, 0xFF9A520A, 0xFF3A2F18, 0xFFE3A94B, (c) => createRoomFlow(c)),
      ('send', tr('Send reminder'), 0xFFFBE7EC, 0xFFB42318, 0xFF3A2026, 0xFFF08A80, null),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: LayoutBuilder(
        builder: (context, cons) {
          const gap = 10.0;
          final w = (cons.maxWidth - gap * 2) / 3;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final t in tiles)
                SizedBox(
                  width: w,
                  child: _CreateTile(
                    icon: t.$1,
                    label: t.$2,
                    bg: Color(dark ? t.$5 : t.$3),
                    fg: Color(dark ? t.$6 : t.$4),
                    circle: Colors.white.withValues(alpha: dark ? .09 : .7),
                    onTap: t.$7 == null ? () => showToast(context, tr('Coming soon'), kind: ToastKind.info) : () => onPick(t.$7!),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CreateTile extends StatefulWidget {
  const _CreateTile({required this.icon, required this.label, required this.bg, required this.fg, required this.circle, required this.onTap});
  final String icon, label;
  final Color bg, fg, circle;
  final VoidCallback onTap;
  @override
  State<_CreateTile> createState() => _CreateTileState();
}

class _CreateTileState extends State<_CreateTile> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final c = context.c;
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down && !reduce ? .95 : 1,
          duration: reduce ? Duration.zero : const Duration(milliseconds: 150),
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 16, 6, 14),
            decoration: BoxDecoration(color: widget.bg, borderRadius: BorderRadius.circular(24)),
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(color: widget.circle, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: HmIcon(widget.icon, size: 24, sw: 2, color: widget.fg),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: hmText(13, w: 800, height: 1.2, color: c.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
