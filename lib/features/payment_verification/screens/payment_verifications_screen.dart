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
        title: 'Reference already used',
        message: '$other already paid with reference ${item.transactionId}. Only confirm when this money really arrived too.',
        ok: 'It arrived',
        tone: Tone.amber,
        danger: false,
      );
      if (!sure || !mounted) return;
    }
    await _run(item, (repo) => repo.approve(item.id, referenceChecked: other != null), done: 'Payment confirmed');
  }

  Future<void> _reject(PaymentVerificationItem item) async {
    final reason = await askReason(context, title: 'Reject payment', message: '${item.tenantName} sees this reason.', ok: 'Reject');
    if (reason == null || !mounted) return;
    await _run(item, (repo) => repo.reject(item.id, reason), done: 'Payment rejected');
  }

  Future<void> _refund(PaymentVerificationItem item) async {
    final back = await askMoneyBack(
      context,
      title: 'Record refund',
      message: 'The booking of ${item.tenantName} was cancelled. Pay ${inr(item.amount)} back first, then save it here.',
      amount: item.amount,
    );
    if (back == null || !mounted) return;
    final payments = ref.read(paymentRepositoryProvider);
    await _run(item, (_) => payments.recordRefund(item.id, method: back.method, reference: back.reference), done: 'Refund recorded');
  }

  @override
  Widget build(BuildContext context) {
    final refunds = ref.watch(refundsDueProvider).valueOrNull ?? const <PaymentVerificationItem>[];
    final itemsAsync = ref.watch(paymentVerificationsProvider).whenData((items) => [...items, ...refunds]);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Verification')),
      body: RefreshIndicator(
        onRefresh: () {
          ref.invalidate(refundsDueProvider);
          return ref.refresh(paymentVerificationsProvider.future);
        },
        child: AsyncListView<PaymentVerificationItem>(
          asyncValue: itemsAsync,
          emptyIcon: Icons.verified_outlined,
          emptyMessage: 'No payments awaiting verification.',
          separator: false,
          itemBuilder: (context, item) {
            final isBusy = _busyId == item.id;
            return AppListCard(
              leading: const AppListIcon(icon: Icons.verified_outlined),
              title: item.tenantName,
              subtitle: 'Room ${item.roomNumber} · ${inr(item.amount)} via ${methodLabel(item.paymentMethod)}'
                  '${item.transactionId != null ? ' · Txn ${item.transactionId}' : ''}'
                  '${item.canBeRefunded ? '\nBooking cancelled: pay this money back' : item.referenceUsedBy != null ? '\nReference also used by ${item.referenceUsedBy}' : ''}',
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : item.canBeRefunded
                  ? HmButton(label: 'Refund', size: BtnSize.sm, kind: BtnKind.soft, onTap: () => _refund(item))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(tooltip: 'Confirm', icon: const HmIcon('check', color: AppColors.success), onPressed: () => _approve(item)),
                        IconButton(tooltip: 'Reject', icon: const HmIcon('x', color: AppColors.danger), onPressed: () => _reject(item)),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
