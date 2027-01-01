import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/invoice.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../core/l10n/l10n.dart';

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(invoicesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Invoices'))),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(invoicesProvider.future),
        child: AsyncListView<Invoice>(
          asyncValue: invoicesAsync,
          onLoadMore: () => ref.read(invoicesProvider.notifier).loadMore(),
          emptyIcon: Icons.receipt_long_outlined,
          emptyMessage: tr('No invoices yet.'),
          separator: false,
          itemBuilder: (context, invoice) => AppListCard(
            leading: const AppListIcon(icon: Icons.receipt_long_outlined),
            title: invoice.invoiceNumber,
            subtitle: tr('{0} · Due {1}', [invoice.tenantName, invoice.dueDate]),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${invoice.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                StatusChip(
                  label: invoice.isOverdue ? 'Overdue' : invoice.statusLabel,
                  color: invoice.isOverdue ? AppColors.danger : statusColor(invoice.status),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
