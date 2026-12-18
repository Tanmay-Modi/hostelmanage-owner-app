import 'package:flutter/material.dart';
import '../../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/deposit.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'record_deposit_screen.dart';

class DepositsScreen extends ConsumerWidget {
  const DepositsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final depositsAsync = ref.watch(depositsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Deposits')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .push(HmPageRoute(hideTabBar: true, builder: (_) => const RecordDepositScreen()))
            .then((_) => ref.invalidate(depositsProvider)),
        child: const HmIcon('plus'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(depositsProvider.future),
        child: AsyncListView<Deposit>(
          asyncValue: depositsAsync,
          emptyIcon: Icons.savings_outlined,
          emptyMessage: 'No deposits recorded yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, deposit) => AppListCard(
            leading: const AppListIcon(icon: Icons.savings_outlined),
            title: deposit.tenantName,
            subtitle: 'Collected ${deposit.collectedOn} via ${deposit.paymentMethod}',
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${deposit.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                StatusChip(label: deposit.status, color: statusColor(deposit.status)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
