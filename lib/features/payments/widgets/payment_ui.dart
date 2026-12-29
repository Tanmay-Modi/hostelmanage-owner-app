import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/payment.dart';
import '../../../shared/ui/ui.dart';
import '../payment_math.dart';
import 'money_sheets.dart';
import 'payment_flows.dart';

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
      'online' || 'razorpay' => 'globe',
      'wallet' => 'wallet',
      _ => 'rupee',
    };

String methodLabel(String? m) => kPaymentMethods[m] ?? (m == null || m.isEmpty ? 'Not recorded' : m == 'deposit' ? 'From deposit' : m == 'razorpay' ? 'Paid online' : m);

/// With the paise, for amounts that have to add up: ₹7,628.69.
String _inrPaise(double v) {
  final [rupees, paise] = v.toStringAsFixed(2).split('.');
  return '${inr(int.parse(rupees))}.$paise';
}

/// "Dec rent" style label for the month a payment belongs to.
String paymentForLabel(Payment p, {bool full = false}) {
  final m = paymentMonth(p);
  if (m == null) return 'Rent';
  return full ? '${kFullMonths[m.month - 1]} ${m.year}' : '${kMonths[m.month - 1]} rent';
}

/// When the payment was made (paid) — falls back to its due date.
DateTime? paymentWhen(Payment p) => parseDateTime(p.paidAt) ?? paymentDue(p);

/// Status of a bill. A part-paid one is red when the rest of it is late.
class BillBadge extends StatelessWidget {
  const BillBadge(this.payment, {super.key, this.height = 22});
  final Payment payment;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = payment;
    final st = payState(p);
    if (isPartPaid(p)) {
      final late = st == 'overdue';
      return HmBadge('Part paid', tone: late ? Tone.red : Tone.amber, icon: late ? 'alert' : 'clock', height: height);
    }
    if (st == 'review') return StatusBadge(st, label: 'Check payment', height: height);
    if (st == 'paid' && p.status != 'paid') return HmBadge(p.statusLabel, height: height); // waived or refunded
    return StatusBadge(st, label: p.statusLabel.isNotEmpty && st == p.status ? p.statusLabel : null, height: height);
  }
}

Future<void> openPayment(BuildContext context, Payment p) => hmPush(context, PaymentDetailScreen(payment: p));

/// `payRow()`: a bill, or with [money] only the money that arrived for it on
/// one day.
class PayRow extends StatelessWidget {
  const PayRow({super.key, required this.payment, this.money});
  final Payment payment;
  final PaymentReceipt? money;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final p = payment;
    final money = this.money;
    final st = money != null ? 'paid' : payState(p);
    final received = isReceived(p);
    final part = money == null && isPartPaid(p);
    final paidOn = money == null ? p.paidAt : money.receivedOn;
    final method = money == null ? p.paymentMethod : money.paymentMethod;
    final deposit = money == null ? p.depositAmount : money.depositAmount;
    final onePart = money != null && money.amount < p.amount;
    final when = parseDateTime(paidOn) ?? paymentDue(p);
    final hasTime = paidOn != null && paidOn.contains('T');
    final whenText = when == null ? '' : (st == 'paid' ? (hasTime ? dtfmt(when) : dfmt(when)) : 'due ${dfmt(when)}');
    return HmListItem(
      leading: HmAvatar(name: p.tenantName, size: 34),
      titleWidget: Text(p.tenantName.isEmpty ? 'Tenant' : p.tenantName, style: T.liTitle(context), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitleWidget: Row(children: [
        if (st == 'paid') ...[HmIcon(methodIcon(method), size: 13, sw: 2, color: c.text2), const SizedBox(width: 4)],
        Flexible(
          child: Text(
            [
              if (part) '${inr(receivedAmount(p))} of ${inr(p.amount)} received' else if (st == 'paid') methodLabel(method) else 'Room ${p.roomNumber}',
              if (whenText.isNotEmpty) whenText,
              if (onePart) 'part of ${inr(p.amount)}',
            ].join(' · '),
            style: T.liSub(context),
            maxLines: part || onePart ? 2 : 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ]),
      trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
        Text(
          part ? '${inr(leftToPay(p))} left' : received ? '+${inr(money?.amount ?? receivedAmount(p))}' : inr(p.amount),
          style: hmText(15, w: 700, tabular: true, color: st == 'overdue' ? c.danger : st == 'due' ? c.warning : received ? c.success : c.text2),
        ),
        if (st == 'paid')
          Text(
            money == null && p.status != 'paid' ? p.statusLabel : (deposit > 0 ? 'incl. ${inr(deposit)} deposit' : paymentForLabel(p)),
            style: T.xs(context, color: c.text2),
          )
        else
          BillBadge(p, height: 18),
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
    // The record as it is now: money may have been added or taken back.
    final p = [
          ...?ref.watch(paymentsProvider).valueOrNull,
          if (payment.tenantId != null) ...?ref.watch(tenantPaymentsProvider(payment.tenantId!)).valueOrNull,
        ].where((x) => x.id == payment.id).firstOrNull ??
        payment;
    final st = payState(p);
    final paid = st == 'paid';
    final part = isPartPaid(p);
    final got = receivedAmount(p);
    final when = paymentWhen(p);
    final hostel = ref.watch(selectedPropertyProvider).valueOrNull?.name;
    final due = paymentDue(p);
    final hasDeposit = p.depositAmount > 0;
    final rent = p.rentAmount ?? p.income;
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
            Text(
              p.status == 'paid' ? 'Payment received' : paid ? p.statusLabel : st == 'review' ? 'Sent by the tenant, to be checked' : part ? 'Left to pay' : (st == 'overdue' ? 'Payment overdue' : 'Payment due'),
              textAlign: TextAlign.center,
              style: T.small(context, color: c.text2),
            ),
            Text(inr(part ? leftToPay(p) : p.amount), textAlign: TextAlign.center, style: hmText(36, w: 780, ls: -.03, tabular: true, color: c.text, height: 1.2)),
            if (when != null)
              Text(p.paidAt == null ? 'Due ${dfmt(when, year: true)}' : (p.paidAt!.contains('T') ? dtfmt(when) : dfmt(when, year: true)), textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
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
              ('For', '${paymentForLabel(p, full: true)} · Rent${hasDeposit ? ' + Deposit' : ''}'),
              if (hasDeposit) ...[
                ('Rent', inr(rent)),
                if (p.income > rent) ('Other charges', inr(p.income - rent)),
                ('Deposit', inr(p.depositAmount)),
              ],
              if (got > 0 && got < p.amount) ...[
                ('Bill amount', inr(p.amount)),
                ('Received so far', inr(got)),
              ],
              if (p.receipts.length > 1)
                for (final r in p.receipts) ('Paid ${dstr(r.receivedOn, year: true)}', '${inr(r.amount)} · ${methodLabel(r.paymentMethod)}'),
              if (paid || part)
                (part || p.receipts.length > 1 ? 'Last paid by' : 'Method', Row(mainAxisSize: MainAxisSize.min, children: [
                  HmIcon(methodIcon(p.paymentMethod), size: 14, sw: 2, color: c.text),
                  const SizedBox(width: 4),
                  Text(methodLabel(p.paymentMethod), style: hmText(14.5, w: 600, color: c.text)),
                ])),
              if (due != null) ('Due date', dfmt(due, year: true)),
              ('Status', BillBadge(p)),
              ('Receipt no.', p.id),
              if ((p.notes ?? '').isNotEmpty) ('Notes', Text(p.notes!, textAlign: TextAlign.right, style: hmText(14.5, w: 500, color: c.text))),
              if (hostel != null) ('Hostel', hostel),
            ]),
          ]),
        ),
        for (final o in p.onlineParts) ...[
          GroupLabel(o.testMode ? 'Paid online (test, no real money)' : 'Paid online'),
          HmCard(
            child: KvList([
              ('Paid by the tenant', _inrPaise(o.amount)),
              if (o.fees != null) ('Razorpay fees', '− ${_inrPaise(o.fees!)}'),
              if ((o.commission ?? 0) > 0) ('Platform commission', '− ${_inrPaise(o.commission!)}'),
              if (o.ownerShare != null) ('You get', _inrPaise(o.ownerShare!)),
              ('Status', o.statusLabel),
            ]),
          ),
        ],
        if (canBePaid(p) && p.bookingId != null) ...[
          const SizedBox(height: 16),
          HmButton(label: 'Record payment', icon: 'rupee', block: true, onTap: () => recordPaymentFlow(context, bill: p)),
        ],
        if (p.canBeRefunded) ...[
          const SizedBox(height: 16),
          HmButton(label: 'Record refund', icon: 'repeat', block: true, onTap: () => _refund(context, p)),
        ],
        if (p.canUndo) ...[
          const SizedBox(height: 10),
          HmButton(label: 'Undo payment', kind: BtnKind.ghost, block: true, onTap: () => _undo(context, p)),
        ],
      ],
    );
  }

  Future<void> _undo(BuildContext context, Payment p) async {
    final providers = context.providers;
    final last = p.receipts.lastOrNull;
    final reason = await askReason(
      context,
      title: 'Undo payment',
      message: 'Only for money that was recorded by mistake. ${last == null ? 'The payment' : inr(last.amount)} is taken back and the bill is open again.',
      ok: 'Undo payment',
    );
    if (reason == null || !context.mounted) return;
    if (await runGuarded(context, () => providers.read(paymentRepositoryProvider).undo(p.id, reason), success: 'Payment taken back')) _reload(providers);
  }

  Future<void> _refund(BuildContext context, Payment p) async {
    final providers = context.providers;
    final back = await askMoneyBack(
      context,
      title: 'Record refund',
      message: 'The booking was cancelled. Pay ${inr(receivedAmount(p))} back to ${p.tenantName} first, then save it here.',
      amount: receivedAmount(p),
    );
    if (back == null || !context.mounted) return;
    final saved = await runGuarded(
      context,
      () => providers.read(paymentRepositoryProvider).recordRefund(p.id, method: back.method, reference: back.reference),
      success: 'Refund recorded',
    );
    if (saved) _reload(providers);
  }

  void _reload(ProviderContainer providers) {
    for (final x in [paymentsProvider, refundsDueProvider, propertyReportProvider]) {
      providers.invalidate(x);
    }
  }
}
