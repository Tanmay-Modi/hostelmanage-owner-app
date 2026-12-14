import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/icon_tile.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../complaints/screens/complaints_screen.dart';
import '../../food_menu/screens/food_menu_screen.dart';
import '../../gate_pass/screens/gate_passes_screen.dart';
import '../../staff/screens/staff_screen.dart';

/// Hub tab bundling the "run the hostel day to day" modules — Gate Pass,
/// Complaints, Food Menu, Staff — behind one stat-tile overview, matching
/// the design prototype's "Operations" tab grouping.
class OperationsHubScreen extends ConsumerWidget {
  const OperationsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gatePassesAsync = ref.watch(gatePassesProvider);
    final complaintsAsync = ref.watch(complaintsProvider);
    final staffAsync = ref.watch(staffProvider);
    final pendingBookingsAsync = ref.watch(pendingBookingsProvider);

    final pendingGatePasses = gatePassesAsync.maybeWhen(
      data: (list) => list.where((g) => g.status == 'pending').length,
      orElse: () => null,
    );
    final openComplaints = complaintsAsync.maybeWhen(
      data: (list) => list.where((c) => c.status == 'open' || c.status == 'pending').length,
      orElse: () => null,
    );
    final staffCount = staffAsync.maybeWhen(data: (list) => list.length, orElse: () => null);
    final pendingBookings = pendingBookingsAsync.maybeWhen(data: (list) => list.length, orElse: () => null);

    return Scaffold(
      appBar: AppBar(title: const Text('Operations')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(gatePassesProvider);
          ref.invalidate(complaintsProvider);
          ref.invalidate(staffProvider);
          ref.invalidate(pendingBookingsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.3,
              children: [
                StatTile(
                  icon: LucideIcons.qr_code,
                  tileColor: TileColor.amber,
                  label: 'Gate Passes Waiting',
                  value: pendingGatePasses?.toString() ?? '—',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GatePassesScreen())),
                ),
                StatTile(
                  icon: LucideIcons.triangle_exclamation_point,
                  tileColor: TileColor.red,
                  label: 'Open Complaints',
                  value: openComplaints?.toString() ?? '—',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ComplaintsScreen())),
                ),
                StatTile(
                  icon: LucideIcons.calendar_clock,
                  tileColor: TileColor.blue,
                  label: 'Bookings Pending',
                  value: pendingBookings?.toString() ?? '—',
                ),
                StatTile(
                  icon: LucideIcons.badge_check,
                  tileColor: TileColor.teal,
                  label: 'Staff',
                  value: staffCount?.toString() ?? '—',
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StaffScreen())),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Tools', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            AppListCard(
              leading: const IconTile(icon: LucideIcons.qr_code, tileColor: TileColor.amber),
              title: 'Gate Pass',
              subtitle: 'Approve, scan, and verify tenant gate passes',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GatePassesScreen())),
            ),
            AppListCard(
              leading: const IconTile(icon: LucideIcons.triangle_exclamation_point, tileColor: TileColor.red),
              title: 'Complaints',
              subtitle: 'Track and resolve tenant complaints',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ComplaintsScreen())),
            ),
            AppListCard(
              leading: const IconTile(icon: LucideIcons.utensils, tileColor: TileColor.green),
              title: 'Food & Mess',
              subtitle: "Manage the week's menu",
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FoodMenuScreen())),
            ),
            AppListCard(
              leading: const IconTile(icon: LucideIcons.badge_check, tileColor: TileColor.teal),
              title: 'Staff',
              subtitle: 'Manage staff members and roles',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StaffScreen())),
            ),
          ],
        ),
      ),
    );
  }
}
