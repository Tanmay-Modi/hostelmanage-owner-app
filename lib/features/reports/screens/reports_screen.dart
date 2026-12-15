import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/fade_in_item.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/utils/error_message.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(propertyReportProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(propertyReportProvider.future),
        child: reportAsync.when(
          data: (report) {
            if (report == null) {
              return ListView(children: const [Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No property found.')))]);
            }
            final occupancy = report.occupancy;
            final revenue = report.revenue;
            final profit = report.profit;
            final payments = report.payments;
            final complaints = report.complaints;
            final colors = context.colors;

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text('${report.periodFrom} — ${report.periodTo}', style: TextStyle(color: colors.textSecondary)),
                const SizedBox(height: AppSpacing.md),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 1.6,
                  children: [
                    for (final (i, tile) in <StatTile>[
                      StatTile(label: 'Occupancy Rate', value: '${occupancy['occupancy_rate'] ?? 0}%'),
                      StatTile(label: 'Occupied Beds', value: '${occupancy['occupied_beds'] ?? 0}/${occupancy['total_beds'] ?? 0}'),
                      StatTile(label: 'Rent Collected', value: '₹${revenue['rent_collected'] ?? 0}', valueColor: colors.success),
                      StatTile(label: 'Pending Rent', value: '₹${revenue['pending_rent'] ?? 0}', valueColor: colors.warning),
                      StatTile(label: 'Net Profit', value: '₹${profit['net_profit'] ?? 0}', valueColor: colors.success),
                      StatTile(label: 'Total Expenses', value: '₹${profit['total_expenses'] ?? 0}', valueColor: colors.danger),
                      StatTile(label: 'Unpaid Tenants', value: '${payments['unpaid_tenants'] ?? 0}'),
                      StatTile(label: 'Open Complaints', value: '${complaints['pending'] ?? 0}', valueColor: colors.danger),
                    ].indexed)
                      FadeInItem(index: i, child: tile),
                  ],
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load report.'))),
        ),
      ),
    );
  }
}
