import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/deposit.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'record_deposit_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class DepositsScreen extends ConsumerWidget {
  const DepositsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final depositsAsync = ref.watch(depositsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Deposits')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const RecordDepositScreen()))
            .then((_) => ref.invalidate(depositsProvider)),
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(depositsProvider.future),
        child: AsyncListView<Deposit>(
          asyncValue: depositsAsync,
          emptyIcon: LucideIcons.piggy_bank,
          emptyMessage: 'No deposits recorded yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, deposit) => AppListCard(
            leading: const AppListIcon(icon: LucideIcons.piggy_bank),
            title: deposit.tenantName,
            subtitle: 'Collected ${deposit.collectedOn} via ${deposit.paymentMethod}',
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${deposit.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                StatusChip(label: deposit.status, color: statusColor(context, deposit.status)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
