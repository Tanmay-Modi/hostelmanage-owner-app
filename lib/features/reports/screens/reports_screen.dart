import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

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

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text('${report.periodFrom} — ${report.periodTo}', style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: AppSpacing.md),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                  childAspectRatio: 1.6,
                  children: [
                    _StatTile(label: 'Occupancy Rate', value: '${occupancy['occupancy_rate'] ?? 0}%'),
                    _StatTile(label: 'Occupied Beds', value: '${occupancy['occupied_beds'] ?? 0}/${occupancy['total_beds'] ?? 0}'),
                    _StatTile(label: 'Rent Collected', value: '₹${revenue['rent_collected'] ?? 0}'),
                    _StatTile(label: 'Pending Rent', value: '₹${revenue['pending_rent'] ?? 0}'),
                    _StatTile(label: 'Net Profit', value: '₹${profit['net_profit'] ?? 0}'),
                    _StatTile(label: 'Total Expenses', value: '₹${profit['total_expenses'] ?? 0}'),
                    _StatTile(label: 'Unpaid Tenants', value: '${payments['unpaid_tenants'] ?? 0}'),
                    _StatTile(label: 'Open Complaints', value: '${complaints['pending'] ?? 0}'),
                  ],
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Could not load report: $error')),
        ),
      ),
    );
  }
}
