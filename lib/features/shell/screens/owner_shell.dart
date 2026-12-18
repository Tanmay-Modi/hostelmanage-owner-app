import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/icons/app_icons.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../more/screens/more_hub_screen.dart';
import '../../operations/screens/operations_hub_screen.dart';
import '../../payments/screens/payments_screen.dart';
import '../../tenants/screens/tenants_screen.dart';

final _operationsBadgeCountProvider = Provider.autoDispose<int>((ref) {
  final gatePasses = ref.watch(gatePassesProvider).maybeWhen(
        data: (list) => list.where((g) => g.status == 'pending').length,
        orElse: () => 0,
      );
  // Complaint status is open|in_progress|resolved|closed — there's no
  // 'pending' value for complaints, only for gate passes above.
  final complaints = ref.watch(complaintsProvider).maybeWhen(
        data: (list) => list.where((c) => c.status == 'open').length,
        orElse: () => 0,
      );
  return gatePasses + complaints;
});

class OwnerShell extends ConsumerStatefulWidget {
  const OwnerShell({super.key});

  @override
  ConsumerState<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends ConsumerState<OwnerShell> with SingleTickerProviderStateMixin {
  int _index = 0;
  late final AnimationController _tabFadeController =
      AnimationController(vsync: this, duration: AppMotion.tabFade, value: 1);

  static const _screens = [
    DashboardScreen(),
    TenantsScreen(),
    PaymentsScreen(),
    OperationsHubScreen(),
    MoreHubScreen(),
  ];

  static const _tabs = [
    (icon: AppIcon.home, label: 'Home'),
    (icon: AppIcon.users, label: 'Tenants'),
    (icon: AppIcon.wallet, label: 'Payments'),
    (icon: AppIcon.ops, label: 'Operations'),
    (icon: AppIcon.grid, label: 'More'),
  ];

  late final List<ScrollController> _scrollControllers = List.generate(_tabs.length, (_) => ScrollController());

  @override
  void dispose() {
    for (final c in _scrollControllers) {
      c.dispose();
    }
    _tabFadeController.dispose();
    super.dispose();
  }

  void _onTabTap(int i) {
    if (i == _index) {
      // Re-tap the active tab: scroll its root back to top (spec 5).
      final controller = _scrollControllers[i];
      if (controller.hasClients) {
        controller.animateTo(0, duration: AppMotion.push, curve: AppMotion.spring);
      }
      return;
    }
    setState(() => _index = i);
    _tabFadeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final operationsBadge = ref.watch(_operationsBadgeCountProvider);
    final wide = MediaQuery.sizeOf(context).width >= 760;

    final tabFadeCurve = CurvedAnimation(parent: _tabFadeController, curve: Curves.easeOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ignore: avoid_print
      debugPrint('=== DUMP2 START ===');
      debugDumpRenderTree();
      // ignore: avoid_print
      debugPrint('=== DUMP2 END ===');
    });

    return Scaffold(
      body: FadeTransition(
        opacity: tabFadeCurve,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.006), end: Offset.zero).animate(tabFadeCurve),
          child: IndexedStack(
            index: _index,
            children: [
              for (final (i, screen) in _screens.indexed)
                PrimaryScrollController(controller: _scrollControllers[i], child: screen),
            ],
          ),
        ),
      ),
      floatingActionButton: kDebugMode
          ? FloatingActionButton.small(
              heroTag: 'debugUiKit',
              tooltip: 'UI Kit (debug)',
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.debugUiKit),
              child: const Icon(Icons.palette_outlined),
            )
          : null,
      bottomNavigationBar: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 520 : double.infinity),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xxl),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    height: 68,
                    decoration: BoxDecoration(
                      color: colors.tabbarBg,
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      boxShadow: AppShadows.tabbar,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final tabWidth = constraints.maxWidth / _tabs.length;
                        return Stack(
                          children: [
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 350),
                              curve: AppMotion.spring,
                              left: tabWidth * _index + 6,
                              top: 6,
                              width: tabWidth - 12,
                              height: 68 - 12,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.primarySoft,
                                  borderRadius: BorderRadius.circular(AppRadius.xl),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                for (final (i, tab) in _tabs.indexed)
                                  Expanded(
                                    child: _TabButton(
                                      icon: tab.icon,
                                      label: tab.label,
                                      active: _index == i,
                                      badgeCount: i == 3 ? operationsBadge : 0,
                                      onTap: () => _onTabTap(i),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatefulWidget {
  const _TabButton({required this.icon, required this.label, required this.active, required this.badgeCount, required this.onTap});

  final AppIcon icon;
  final String label;
  final bool active;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  State<_TabButton> createState() => _TabButtonState();
}

class _TabButtonState extends State<_TabButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: AppMotion.press,
        scale: _pressed ? 0.88 : 1,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 180),
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: widget.active ? colors.primary : colors.textSecondary,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                duration: const Duration(milliseconds: 250),
                curve: AppMotion.spring,
                scale: widget.active ? 1.06 : 1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: AppMotion.spring,
                  transform: Matrix4.translationValues(0, widget.active ? -1 : 0, 0),
                  child: Badge(
                    isLabelVisible: widget.badgeCount > 0,
                    backgroundColor: AppFixedColors.dangerSolid,
                    label: Text('${widget.badgeCount}'),
                    child: AppIconView(
                      widget.icon,
                      size: 23,
                      stroke: 1.9,
                      color: widget.active ? colors.primary : colors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(widget.label),
            ],
          ),
        ),
      ),
    );
  }
}
