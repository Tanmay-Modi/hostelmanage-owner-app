import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/leave_balance.dart';
import '../../../shared/widgets/empty_state.dart';

class LeaveBalancesScreen extends ConsumerWidget {
  const LeaveBalancesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balancesAsync = ref.watch(leaveBalancesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Leave Balances')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(leaveBalancesProvider.future),
        child: AsyncListView<LeaveBalance>(
          asyncValue: balancesAsync,
          emptyIcon: Icons.event_busy_outlined,
          emptyMessage: 'No leave balances configured yet.',
          itemBuilder: (context, balance) => ListTile(
            title: Text('${balance.staffName} · ${balance.leaveType}'),
            subtitle: Text('Allocated: ${balance.allocated.toStringAsFixed(0)} · Used: ${balance.used.toStringAsFixed(0)} · Pending: ${balance.pending.toStringAsFixed(0)}'),
            trailing: Text(
              '${balance.remaining.toStringAsFixed(0)} left',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
