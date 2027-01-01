import 'package:flutter/material.dart';
import '../../payments/widgets/payment_ui.dart';
import '../../payments/widgets/money_sheets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/deposit.dart';
import '../../../shared/ui/ui.dart' hide EmptyState;
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'record_deposit_screen.dart';
import '../../../core/l10n/l10n.dart';

class DepositsScreen extends ConsumerWidget {
  const DepositsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final depositsAsync = ref.watch(depositsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Deposits'))),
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
          onLoadMore: () => ref.read(depositsProvider.notifier).loadMore(),
          emptyIcon: Icons.savings_outlined,
          emptyMessage: tr('No deposits recorded yet. Tap + to add one.'),
          separator: false,
          itemBuilder: (context, deposit) => AppListCard(
            leading: const AppListIcon(icon: Icons.savings_outlined),
            title: deposit.tenantName,
            subtitle: tr('Collected {0} · {1}{2}', [dstr(deposit.collectedOn), methodLabel(deposit.paymentMethod), (deposit.refundableAmount ?? 0) > 0 ? tr(' · {0} held', [inr(deposit.refundableAmount!)]) : '']),
            onTap: () => _open(context, deposit),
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

  Future<void> _open(BuildContext context, Deposit d) async {
    final providers = context.providers;
    final held = d.refundableAmount ?? 0;
    final wants = await showHmSheet<bool>(
      context,
      title: d.tenantName,
      builder: (ctx) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        KvList([
          (tr('Deposit'), inr(d.amount)),
          (tr('Collected'), dstr(d.collectedOn, year: true)),
          (tr('Still held'), inr(held)),
        ]),
        const SizedBox(height: 16),
        if (held > 0)
          HmButton(label: tr('Record refund'), block: true, onTap: () => Navigator.of(ctx).pop(true))
        else
          HmButton(label: tr('Close'), kind: BtnKind.ghost, block: true, onTap: () => Navigator.of(ctx).pop()),
      ]),
    );
    if (wants != true || !context.mounted) return;
    final back = await askMoneyBack(
      context,
      title: tr('Refund deposit'),
      message: tr('Money you gave back to {0}. For a tenant who leaves, use “Check out tenant”: it also pays the open bills.', [d.tenantName]),
      amount: held,
      fixed: false,
      askDate: true,
    );
    if (back == null || !context.mounted) return;
    await runGuarded(
      context,
      () => providers.read(depositRepositoryProvider).refund(d.id, amount: back.amount, paymentMethod: back.method, refundedOn: back.date, transactionId: back.reference),
      success: tr('Refund recorded'),
    );
    providers.invalidate(depositsProvider);
  }
}
