import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../more/screens/more_hub_screen.dart';
import '../../operations/screens/operations_hub_screen.dart';
import '../../payments/screens/payments_screen.dart';
import '../../tenants/screens/tenants_screen.dart';

class OwnerShell extends StatefulWidget {
  const OwnerShell({super.key});

  @override
  State<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends State<OwnerShell> {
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
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppRadius.xxl),
              boxShadow: context.shadows.raised,
            ),
            child: Row(
              children: [
                for (final (i, tab) in _tabs.indexed)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      onTap: () => setState(() => _index = i),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _index == i ? colors.primary : colors.textTertiary,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(tab.icon, size: 22, color: _index == i ? colors.primary : colors.textTertiary),
                            const SizedBox(height: 4),
                            Text(tab.label),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
