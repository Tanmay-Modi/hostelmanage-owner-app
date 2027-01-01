import 'package:flutter/material.dart';
import '../../payments/widgets/payment_ui.dart';
import '../../payments/widgets/money_sheets.dart';
import '../../../core/repositories/payment_verification_repository.dart';
import '../../../shared/ui/ui.dart' hide EmptyState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/payment_verification.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../core/l10n/l10n.dart';

class PaymentVerificationsScreen extends ConsumerStatefulWidget {
  const PaymentVerificationsScreen({super.key});

  @override
  ConsumerState<PaymentVerificationsScreen> createState() => _PaymentVerificationsScreenState();
}

class _PaymentVerificationsScreenState extends ConsumerState<PaymentVerificationsScreen> {
  String? _busyId;

  Future<void> _run(PaymentVerificationItem item, Future<void> Function(PaymentVerificationRepository repo) action, {String? done}) async {
    final providers = context.providers;
    setState(() => _busyId = item.id);
    await runGuarded(context, () => action(providers.read(paymentVerificationRepositoryProvider)), success: done);
    // Also when it failed: someone else may have handled it.
    for (final p in [paymentVerificationsProvider, refundsDueProvider, paymentsProvider, pendingBookingsProvider]) {
      providers.invalidate(p);
    }
    if (mounted) setState(() => _busyId = null);
  }

  Future<void> _approve(PaymentVerificationItem item) async {
    final other = item.referenceUsedBy;
    if (other != null) {
      final sure = await confirmDialog(
        context,
        title: tr('Reference already used'),
        message: tr('{0} already paid with reference {1}. Only confirm when this money really arrived too.', [other, item.transactionId]),
        ok: tr('It arrived'),
        tone: Tone.amber,
        danger: false,
      );
      if (!sure || !mounted) return;
    }
    await _run(item, (repo) => repo.approve(item.id, referenceChecked: other != null), done: tr('Payment confirmed'));
  }

  Future<void> _reject(PaymentVerificationItem item) async {
    final reason = await askReason(context, title: tr('Reject payment'), message: tr('{0} sees this reason.', [item.tenantName]), ok: tr('Reject'));
    if (reason == null || !mounted) return;
    await _run(item, (repo) => repo.reject(item.id, reason), done: tr('Payment rejected'));
  }

  Future<void> _refund(PaymentVerificationItem item) async {
    final back = await askMoneyBack(
      context,
      title: tr('Record refund'),
      message: tr('The booking of {0} was cancelled. Pay {1} back first, then save it here.', [item.tenantName, inr(item.amount)]),
      amount: item.amount,
    );
    if (back == null || !mounted) return;
    final payments = ref.read(paymentRepositoryProvider);
    await _run(item, (_) => payments.recordRefund(item.id, method: back.method, reference: back.reference), done: tr('Refund recorded'));
  }

  @override
  Widget build(BuildContext context) {
    final refunds = ref.watch(refundsDueProvider).valueOrNull ?? const <PaymentVerificationItem>[];
    final itemsAsync = ref.watch(paymentVerificationsProvider).whenData((items) => [...items, ...refunds]);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Payment Verification'))),
      body: RefreshIndicator(
        onRefresh: () {
          ref.invalidate(refundsDueProvider);
          return ref.refresh(paymentVerificationsProvider.future);
        },
        child: AsyncListView<PaymentVerificationItem>(
          asyncValue: itemsAsync,
          emptyIcon: Icons.verified_outlined,
          emptyMessage: tr('No payments awaiting verification.'),
          separator: false,
          itemBuilder: (context, item) {
            final isBusy = _busyId == item.id;
            return AppListCard(
              leading: const AppListIcon(icon: Icons.verified_outlined),
              title: item.tenantName,
              subtitle: tr('Room {0} · {1} via {2}{3}{4}', [item.roomNumber, inr(item.amount), methodLabel(item.paymentMethod), item.transactionId != null ? tr(' · Txn {0}', [item.transactionId]) : '', item.canBeRefunded ? tr('\nBooking cancelled: pay this money back') : item.referenceUsedBy != null ? tr('\nReference also used by {0}', [item.referenceUsedBy]) : '']),
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : item.canBeRefunded
                  ? HmButton(label: tr('Refund'), size: BtnSize.sm, kind: BtnKind.soft, onTap: () => _refund(item))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(tooltip: tr('Confirm'), icon: const HmIcon('check', color: AppColors.success), onPressed: () => _approve(item)),
                        IconButton(tooltip: tr('Reject'), icon: const HmIcon('x', color: AppColors.danger), onPressed: () => _reject(item)),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
