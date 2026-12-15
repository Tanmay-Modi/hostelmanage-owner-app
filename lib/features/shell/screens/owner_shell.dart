import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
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
  final complaints = ref.watch(complaintsProvider).maybeWhen(
        data: (list) => list.where((c) => c.status == 'open' || c.status == 'pending').length,
        orElse: () => 0,
      );
  return gatePasses + complaints;
});

class OwnerShell extends ConsumerStatefulWidget {
  const OwnerShell({super.key});

  @override
  ConsumerState<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends ConsumerState<OwnerShell> {
  int _index = 0;

  static const _screens = [
    DashboardScreen(),
    TenantsScreen(),
    PaymentsScreen(),
    OperationsHubScreen(),
    MoreHubScreen(),
  ];

  static const _tabs = [
    (icon: LucideIcons.house, label: 'Home'),
    (icon: LucideIcons.users, label: 'Tenants'),
    (icon: LucideIcons.wallet, label: 'Payments'),
    (icon: LucideIcons.layout_grid, label: 'Operations'),
    (icon: LucideIcons.menu, label: 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final operationsBadge = ref.watch(_operationsBadgeCountProvider);

    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      floatingActionButton: kDebugMode
          ? FloatingActionButton.small(
              heroTag: 'debugUiKit',
              tooltip: 'UI Kit (debug)',
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.debugUiKit),
              child: const Icon(Icons.palette_outlined),
            )
          : null,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: colors.tabbarBg,
                  borderRadius: BorderRadius.circular(AppRadius.xxl),
                  boxShadow: context.shadows.raised,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final tabWidth = constraints.maxWidth / _tabs.length;
                    return Stack(
                      children: [
                        AnimatedPositioned(
                          duration: AppMotion.push,
                          curve: AppMotion.spring,
                          left: tabWidth * _index + 6,
                          top: 6,
                          width: tabWidth - 12,
                          height: 64 - 12,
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
                                  onTap: () => setState(() => _index = i),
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
    );
  }
}

class _TabButton extends StatefulWidget {
  const _TabButton({required this.icon, required this.label, required this.active, required this.badgeCount, required this.onTap});

  final IconData icon;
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
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: widget.active ? colors.primary : colors.textTertiary,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                duration: const Duration(milliseconds: 180),
                scale: widget.active ? 1.1 : 1,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 180),
                  offset: widget.active ? const Offset(0, -0.08) : Offset.zero,
                  child: Badge(
                    isLabelVisible: widget.badgeCount > 0,
                    backgroundColor: colors.danger,
                    label: Text('${widget.badgeCount}'),
                    child: Icon(widget.icon, size: 22, color: widget.active ? colors.primary : colors.textTertiary),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(widget.label),
            ],
          ),
        ),
      ),
    );
  }
}
