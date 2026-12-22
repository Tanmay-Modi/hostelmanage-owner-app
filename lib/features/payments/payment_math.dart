import '../../data/models/payment.dart';
import '../../shared/ui/hm_core.dart';

/// Derivations of the prototype's `sel.fin()` / `sel.monthly()` from the
/// real payment records (no figures are invented).
DateTime? paymentDue(Payment p) => parseDate(p.dueDate);

/// Month a payment belongs to: its billing period (`YYYY-MM`) if set,
/// otherwise its due date.
DateTime? paymentMonth(Payment p) {
  final bp = p.billingPeriod;
  if (bp != null && RegExp(r'^\d{4}-\d{2}').hasMatch(bp)) {
    return DateTime(int.parse(bp.substring(0, 4)), int.parse(bp.substring(5, 7)));
  }
  final d = paymentDue(p);
  return d == null ? null : DateTime(d.year, d.month);
}

bool isPaid(Payment p) => p.status == 'paid' || p.status == 'waived' || p.status == 'refunded';

bool isOverdue(Payment p, {DateTime? today}) {
  if (isPaid(p)) return false;
  if (p.status == 'overdue') return true;
  final d = paymentDue(p);
  final t = today ?? DateTime.now();
  return d != null && d.isBefore(DateTime(t.year, t.month, t.day));
}

/// `due` = unpaid and not yet late, `overdue`, or `paid`.
String payState(Payment p) => isPaid(p) ? 'paid' : (isOverdue(p) ? 'overdue' : 'due');

class MonthFin {
  MonthFin(this.month, Iterable<Payment> all) {
    for (final p in all) {
      if (p.status == 'rejected') continue;
      final m = paymentMonth(p);
      if (m == null || m.year != month.year || m.month != month.month) continue;
      items.add(p);
      expected += p.amount;
      switch (payState(p)) {
        case 'paid':
          collected += p.amount;
          paidN++;
        case 'overdue':
          overdue += p.amount;
          odN++;
        default:
          due += p.amount;
          dueN++;
      }
    }
  }

  final DateTime month;
  final List<Payment> items = [];
  double expected = 0, collected = 0, due = 0, overdue = 0;
  int paidN = 0, dueN = 0, odN = 0;

  double get pending => due + overdue;
  double get pct => expected == 0 ? 0 : collected / expected * 100;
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

/// Rent standing of one tenant, derived from their payment records
/// (matched by name and current room, since payments carry no tenant id).
class TenantRent {
  TenantRent(this.payments);
  final List<Payment> payments;

  List<Payment> get unpaid => payments.where((p) => p.status != 'rejected' && !isPaid(p)).toList();
  double get balance => unpaid.fold(0.0, (s, p) => s + p.amount);
  double get totalPaid => payments.where(isPaid).fold(0.0, (s, p) => s + p.amount);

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

TenantRent tenantRent(String name, String? room, List<Payment> all) => TenantRent(
      all.where((p) => p.tenantName == name && (room == null || p.roomNumber.isEmpty || p.roomNumber == room)).toList()
        ..sort((a, b) => (b.paidAt ?? b.dueDate).compareTo(a.paidAt ?? a.dueDate)),
    );
