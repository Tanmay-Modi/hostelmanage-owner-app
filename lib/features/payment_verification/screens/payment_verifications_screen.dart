import 'package:flutter/material.dart';
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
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

  Future<void> _approve(PaymentVerificationItem item) async {
    final providers = context.providers;
    setState(() => _busyId = item.id);
    try {
      await ref.read(paymentVerificationRepositoryProvider).approve(item.id);
      providers.invalidate(paymentVerificationsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(PaymentVerificationItem item) async {
    final providers = context.providers;
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject payment'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Reason (shown to tenant)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Reject')),
        ],
      ),
    );
    if (reason == null || reason.isEmpty) return;

    setState(() => _busyId = item.id);
    try {
      await ref.read(paymentVerificationRepositoryProvider).reject(item.id, reason);
      providers.invalidate(paymentVerificationsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(paymentVerificationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Verification')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(paymentVerificationsProvider.future),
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
              subtitle: 'Room ${item.roomNumber} · ₹${item.amount.toStringAsFixed(0)} via ${item.paymentMethod ?? '-'}'
                  '${item.transactionId != null ? ' · Txn ${item.transactionId}' : ''}',
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const HmIcon('check', color: AppColors.success), onPressed: () => _approve(item)),
                        IconButton(icon: const HmIcon('x', color: AppColors.danger), onPressed: () => _reject(item)),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
