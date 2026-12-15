import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/payment.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/icon_tile.dart';
import '../../../shared/widgets/status_chip.dart';
import 'payment_detail_screen.dart';

class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(paymentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(paymentsProvider.future),
        child: AsyncListView<Payment>(
          asyncValue: paymentsAsync,
          emptyIcon: LucideIcons.wallet,
          emptyMessage: 'No payments yet.',
          separator: false,
          itemBuilder: (context, payment) => AppListCard(
            leading: const IconTile(icon: LucideIcons.wallet, tileColor: TileColor.green),
            title: payment.tenantName,
            subtitle: 'Room ${payment.roomNumber} · Due ${payment.dueDate}',
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${payment.amount.toStringAsFixed(0)}', style: kTabularNums.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                StatusChip(label: payment.statusLabel, color: statusColor(context, payment.status)),
              ],
            ),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PaymentDetailScreen(payment: payment))),
          ),
        ),
      ),
    );
  }
}
