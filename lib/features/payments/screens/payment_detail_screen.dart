import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/payment.dart';
import '../../../shared/widgets/receipt_card.dart';
import '../../../shared/widgets/status_chip.dart';

class PaymentDetailScreen extends StatelessWidget {
  const PaymentDetailScreen({super.key, required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Receipt')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: ReceiptCard(
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(payment.tenantName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  StatusChip(label: payment.statusLabel, color: statusColor(context, payment.status)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '₹${payment.amount.toStringAsFixed(0)}',
                style: kTabularNums.copyWith(fontSize: 30, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          bottom: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _KvRow(label: 'Room', value: payment.roomNumber),
              _KvRow(label: 'Billing Period', value: payment.billingPeriod ?? '—'),
              _KvRow(label: 'Due Date', value: payment.dueDate),
              _KvRow(label: 'Paid On', value: payment.paidAt ?? 'Not yet paid'),
              _KvRow(label: 'Payment Method', value: payment.paymentMethod ?? '—'),
            ],
          ),
        ),
      ),
    );
  }
}

class _KvRow extends StatelessWidget {
  const _KvRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: context.colors.textSecondary, fontWeight: FontWeight.w600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
