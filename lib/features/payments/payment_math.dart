import 'dart:math' as math;

import '../../data/models/payment.dart';
import '../../shared/ui/hm_core.dart';

// Derivations of the prototype's `sel.fin()` / `sel.monthly()` from the
// real payment records (no figures are invented).
//
// Money rule, the same as on the owner website:
//  - received money counts in the month it was received, whatever month the
//    bill is for; a bill paid in parts counts part by part;
//  - what is left of an unpaid bill stays in the month it is for;
//  - a security deposit is not income.
//
// A server from before `receipts` doesn't send on which day a part of a bill was
// paid. A part-paid bill then has no date at all, so its money counts in the
// month the bill is for.

DateTime? paymentDue(Payment p) => parseDate(p.dueDate);

/// Month a bill is for: its billing period (`YYYY-MM`) if set,
/// otherwise its due date.
DateTime? paymentMonth(Payment p) {
  final bp = p.billingPeriod;
  if (bp != null && RegExp(r'^\d{4}-\d{2}').hasMatch(bp)) {
    return DateTime(int.parse(bp.substring(0, 4)), int.parse(bp.substring(5, 7)));
  }
  final d = paymentDue(p);
  return d == null ? null : DateTime(d.year, d.month);
}

/// Month the [money] for a bill arrived, or the billing month when no date was
/// recorded.
DateTime? receivedMonth(Payment p, PaymentReceipt money) {
  final d = parseDateTime(money.receivedOn);
  return d == null ? paymentMonth(p) : DateTime(d.year, d.month);
}

/// Nothing left to pay. Includes waived and refunded bills, where the owner may
/// hold no money: use [isReceived] for that.
bool isPaid(Payment p) => p.status == 'paid' || p.status == 'waived' || p.status == 'refunded';

/// Money the owner holds for this bill, any deposit included. What was given
/// back is not there any more.
double receivedAmount(Payment p) => p.status == 'refunded' ? 0 : p.receivedAmount;

bool isReceived(Payment p) => receivedAmount(p) > 0;

/// The money the owner holds for this bill, part by part. When the server
/// doesn't send the parts, all of it is one part, received on the day the bill
/// was paid. Money covers the rent and charges first and the deposit last, like
/// on the server.
List<PaymentReceipt> receiptsOf(Payment p) {
  final got = receivedAmount(p);
  if (got <= 0) return const [];
  if (p.receipts.isNotEmpty) return p.receipts;
  return [PaymentReceipt(amount: got, depositAmount: math.max(0, got - p.income), receivedOn: p.paidAt, paymentMethod: p.paymentMethod)];
}

/// Some of the bill was paid, and the rest still has to be.
bool isPartPaid(Payment p) => isReceived(p) && leftToPay(p) > 0;

double leftToPay(Payment p) => isPaid(p) ? 0 : math.max(0, p.amount - p.receivedAmount);

/// Money can be added to it. Not to one that waits for the owner's check, was
/// rejected, or is settled.
bool canBePaid(Payment p) => const {'pending', 'overdue', 'partial'}.contains(p.status) && leftToPay(p) > 0;

/// What a payment adds to "collected", in whatever month it arrived.
double collectedAmount(Payment p) => receiptsOf(p).fold(0.0, (s, r) => s + r.income);

double leftTotal(Iterable<Payment> ps) => ps.fold(0.0, (s, p) => s + leftToPay(p));

double collectedTotal(Iterable<Payment> ps) => ps.fold(0.0, (s, p) => s + collectedAmount(p));

double depositTotal(Iterable<Payment> ps) => ps.fold(0.0, (s, p) => s + receivedAmount(p) - collectedAmount(p));

/// Money that arrived for a bill; or, without [money], a bill that was closed
/// and for which the owner holds nothing (waived, refunded).
typedef Settled = ({Payment bill, PaymentReceipt? money});

double settledIncome(Iterable<Settled> list) => list.fold(0.0, (s, e) => s + (e.money?.income ?? 0));

double settledDeposits(Iterable<Settled> list) => list.fold(0.0, (s, e) => s + (e.money?.depositAmount ?? 0));

bool isOverdue(Payment p, {DateTime? today}) {
  if (isPaid(p) || isInReview(p)) return false;
  if (p.status == 'overdue') return true;
  final d = paymentDue(p);
  final t = today ?? DateTime.now();
  return d != null && d.isBefore(DateTime(t.year, t.month, t.day));
}

/// The tenant says it is paid, and the owner has yet to check that.
bool isInReview(Payment p) => p.status == 'awaiting_verification';

/// `due` = unpaid and not yet late, `overdue`, `review` (sent by the tenant, to
/// be checked) or `paid`.
String payState(Payment p) => isPaid(p) ? 'paid' : isInReview(p) ? 'review' : (isOverdue(p) ? 'overdue' : 'due');

class MonthFin {
  MonthFin(this.month, Iterable<Payment> all) {
    for (final p in all) {
      if (p.status == 'rejected') continue;
      final money = receiptsOf(p);
      settled.addAll([
        for (final r in money)
          if (_isMonth(receivedMonth(p, r))) (bill: p, money: r),
      ]);
      if (!_isMonth(paymentMonth(p))) continue;
      if (money.isEmpty && isPaid(p)) settled.add((bill: p, money: null));
      items.add(p);
      expected += p.income;
      _billsPaid += collectedAmount(p);
      switch (payState(p)) {
        case 'paid':
          paidN++;
        case 'review':
          inReview += leftToPay(p);
        case 'overdue':
          overdue += leftToPay(p);
          odN++;
        default:
          due += leftToPay(p);
          dueN++;
      }
    }
  }

  final DateTime month;

  /// Bills for this month, paid or not.
  final List<Payment> items = [];

  /// The money that arrived this month, whatever month it was for, and this
  /// month's waived and refunded bills (which add nothing to [collected]).
  final List<Settled> settled = [];

  /// [collected] is money that arrived this month; the others are about the
  /// bills for this month, so collected can be more than expected.
  /// [inReview] is neither due nor collected until the owner checked it.
  double expected = 0, due = 0, overdue = 0, inReview = 0;
  late final double collected = settledIncome(settled);
  int paidN = 0, dueN = 0, odN = 0;

  /// The part of [expected] that is paid by now, in whatever month.
  double _billsPaid = 0;

  bool _isMonth(DateTime? m) => m != null && m.year == month.year && m.month == month.month;

  double get pending => due + overdue;

  /// Bills for this month that were paid for a part.
  List<Payment> get partPaid => items.where(isPartPaid).toList();

  /// The part of [collected] that was for an earlier or later month's bill.
  double get forOtherMonths => settledIncome(settled.where((e) => !_isMonth(paymentMonth(e.bill))));

  /// How much of this month's bills is paid. Not collected / expected: a late
  /// payment for another month would make this month look paid.
  double get pct => paidShare * 100;

  /// Parts of the progress bar; together never more than 1.
  double get paidShare => _share(_billsPaid);
  double get dueShare => _share(due);
  double get overdueShare => _share(overdue);

  double _share(double v) {
    final whole = math.max(expected, _billsPaid + pending + inReview);
    return whole == 0 ? 0 : v / whole;
  }
}

DateTime thisMonth() {
  final n = DateTime.now();
  return DateTime(n.year, n.month);
}

DateTime addMonths(DateTime m, int d) => DateTime(m.year, m.month + d);

/// Last [n] months (oldest first), each with collected vs expected.
List<MonthFin> lastMonths(List<Payment> all, {int n = 6}) {
  final cur = thisMonth();
  return [for (var i = n - 1; i >= 0; i--) MonthFin(addMonths(cur, -i), all)];
}

/// Rent standing of one tenant, derived from their payment records.
class TenantRent {
  TenantRent(this.payments);
  final List<Payment> payments;

  List<Payment> get unpaid => payments.where((p) => p.status != 'rejected' && !isPaid(p) && !isInReview(p)).toList();

  /// Sent by the tenant, waiting for the owner's check.
  double get inReview => leftTotal(payments.where(isInReview));
  double get balance => leftTotal(unpaid);

  /// Bills that were paid for a part.
  List<Payment> get partPaid => unpaid.where(isPartPaid).toList();

  /// The bill for [month] that money can still be added to; with more than one,
  /// the one with the most left. The server adds money to a bill of that billing
  /// month that has at least that much left.
  Payment? openBill(DateTime month) {
    Payment? best;
    for (final p in payments) {
      if (!canBePaid(p) || p.billingPeriod == null || paymentMonth(p) != month) continue;
      if (best == null || leftToPay(p) > leftToPay(best)) best = p;
    }
    return best;
  }

  /// Rent and charges received; the deposit is separate.
  double get totalPaid => collectedTotal(payments);
  double get depositPaid => depositTotal(payments);

  /// What was paid towards the bill for [month], whenever it was paid.
  double paidFor(DateTime month) => collectedTotal(payments.where((p) => paymentMonth(p) == month));

  /// `paid` / `due` / `overdue`, or null when there are no records yet.
  String? get state {
    if (payments.isEmpty) return null;
    final u = unpaid;
    if (u.isEmpty) return 'paid';
    return u.any(isOverdue) ? 'overdue' : 'due';
  }

  /// Earliest due date among unpaid records.
  DateTime? get nextDue {
    DateTime? best;
    for (final p in unpaid) {
      final d = paymentDue(p);
      if (d != null && (best == null || d.isBefore(best))) best = d;
    }
    return best;
  }

  /// Days the oldest unpaid record is late (0 if not late).
  int get daysLate {
    final d = nextDue;
    if (d == null) return 0;
    final n = DateTime.now();
    final diff = DateTime(n.year, n.month, n.day).difference(d).inDays;
    return diff > 0 ? diff : 0;
  }
}

/// [all] payments that belong to one tenant. Matched by id: two tenants can
/// have the same name, and one can have lived in several rooms. Only an older
/// server doesn't send the id; then the name and the room have to do.
TenantRent tenantRent(String tenantId, String name, String? room, List<Payment> all) => TenantRent(
      all.where((p) => p.tenantId != null ? p.tenantId == tenantId : p.tenantName == name && (room == null || p.roomNumber.isEmpty || p.roomNumber == room)).toList()
        ..sort((a, b) => (b.paidAt ?? b.dueDate).compareTo(a.paidAt ?? a.dueDate)),
    );
