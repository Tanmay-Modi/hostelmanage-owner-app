import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/payment.dart';
import '../../../shared/ui/ui.dart';
import '../payment_math.dart';

/// Payment methods accepted by `POST /pg/payments` (key → label).
const kPaymentMethods = {
  'upi': 'UPI',
  'cash': 'Cash',
  'bank_transfer': 'Bank transfer',
  'card': 'Card',
  'online': 'Online payment',
  'net_banking': 'Net banking',
  'cheque': 'Cheque',
  'wallet': 'Wallet',
};

/// `M_IC` — method → Lucide icon.
String methodIcon(String? m) => switch (m) {
      'upi' => 'upi',
      'cash' => 'cash',
      'bank_transfer' || 'net_banking' => 'bank',
      'card' => 'card',
      'cheque' => 'receipt',
      'online' => 'globe',
      'wallet' => 'wallet',
      _ => 'rupee',
    };

String methodLabel(String? m) => kPaymentMethods[m] ?? (m == null || m.isEmpty ? 'Not recorded' : m);

/// "Dec rent" style label for the month a payment belongs to.
String paymentForLabel(Payment p, {bool full = false}) {
  final m = paymentMonth(p);
  if (m == null) return 'Rent';
  return full ? '${kFullMonths[m.month - 1]} ${m.year}' : '${kMonths[m.month - 1]} rent';
}

/// When the payment was made (paid) — falls back to its due date.
DateTime? paymentWhen(Payment p) => parseDateTime(p.paidAt) ?? paymentDue(p);

Future<void> openPayment(BuildContext context, Payment p) => hmPush(context, PaymentDetailScreen(payment: p));

/// `payRow()`.
class PayRow extends StatelessWidget {
  const PayRow({super.key, required this.payment});
  final Payment payment;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final p = payment;
    final st = payState(p);
    final when = paymentWhen(p);
    final hasTime = p.paidAt != null && p.paidAt!.contains('T');
    final whenText = when == null ? '' : (st == 'paid' ? (hasTime ? dtfmt(when) : dfmt(when)) : 'due ${dfmt(when)}');
    return HmListItem(
      leading: HmAvatar(name: p.tenantName, size: 34),
      titleWidget: Text(p.tenantName.isEmpty ? 'Tenant' : p.tenantName, style: T.liTitle(context), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitleWidget: Row(children: [
        if (st == 'paid') ...[HmIcon(methodIcon(p.paymentMethod), size: 13, sw: 2, color: c.text2), const SizedBox(width: 4)],
        Flexible(
          child: Text(
            st == 'paid' ? '${methodLabel(p.paymentMethod)}${whenText.isEmpty ? '' : ' · $whenText'}' : 'Room ${p.roomNumber}${whenText.isEmpty ? '' : ' · $whenText'}',
            style: T.liSub(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ]),
      trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
        Text(st == 'paid' ? '+${inr(p.amount)}' : inr(p.amount), style: hmText(15, w: 700, tabular: true, color: st == 'paid' ? c.success : st == 'overdue' ? c.danger : c.warning)),
        if (st == 'paid') Text(paymentForLabel(p), style: T.xs(context, color: c.text2)) else StatusBadge(st, height: 18),
      ]),
      onTap: () => openPayment(context, p),
    );
  }
}

/// `SCREENS.paymentDetail` — the receipt. Built from the payment record the
/// list already holds (there is no single-payment endpoint).
class PaymentDetailScreen extends ConsumerWidget {
  const PaymentDetailScreen({super.key, required this.payment});
  final Payment payment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final p = payment;
    final st = payState(p);
    final paid = st == 'paid';
    final when = paymentWhen(p);
    final hostel = ref.watch(selectedPropertyProvider).valueOrNull?.name;
    final due = paymentDue(p);
    final tone = paid ? Tone.green : st == 'overdue' ? Tone.red : Tone.amber;
    return HmScreen(
      title: paid ? 'Receipt' : 'Payment',
      large: false,
      hideTabBar: true,
      backLabel: 'Payments',
      children: [
        const SizedBox(height: 8),
        HmCard(
          radius: 24,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: tone.bg(c), shape: BoxShape.circle),
                child: Center(child: HmIcon(paid ? 'check' : st == 'overdue' ? 'alert' : 'clock', size: 26, sw: 2.6, color: tone.fg(c))),
              ),
            ),
            const SizedBox(height: 12),
            Text(paid ? 'Payment received' : (st == 'overdue' ? 'Payment overdue' : 'Payment due'), textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
            Text(inr(p.amount), textAlign: TextAlign.center, style: hmText(36, w: 780, ls: -.03, tabular: true, color: c.text, height: 1.2)),
            if (when != null)
              Text(paid ? (p.paidAt!.contains('T') ? dtfmt(when) : dfmt(when, year: true)) : 'Due ${dfmt(when, year: true)}', textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 18, 0, 6),
              child: LayoutBuilder(builder: (context, box) {
                final n = (box.maxWidth / 9).floor();
                return Row(children: [
                  for (var i = 0; i < n; i++) Expanded(child: Container(height: 1.5, margin: const EdgeInsets.symmetric(horizontal: 2), color: c.border)),
                ]);
              }),
            ),
            KvList([
              (paid ? 'Received from' : 'Tenant', p.tenantName.isEmpty ? '—' : p.tenantName),
              ('Room', p.roomNumber.isEmpty ? '—' : 'Room ${p.roomNumber}'),
              ('For', '${paymentForLabel(p, full: true)} · Rent'),
              if (paid)
                ('Method', Row(mainAxisSize: MainAxisSize.min, children: [
                  HmIcon(methodIcon(p.paymentMethod), size: 14, sw: 2, color: c.text),
                  const SizedBox(width: 4),
                  Text(methodLabel(p.paymentMethod), style: hmText(14.5, w: 600, color: c.text)),
                ])),
              if (due != null) ('Due date', dfmt(due, year: true)),
              ('Status', StatusBadge(st, label: p.statusLabel.isNotEmpty && st == p.status ? p.statusLabel : null)),
              ('Receipt no.', p.id),
              if (hostel != null) ('Hostel', hostel),
            ]),
          ]),
        ),
      ],
    );
  }
}
