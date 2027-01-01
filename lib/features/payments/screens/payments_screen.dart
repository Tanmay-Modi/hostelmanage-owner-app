import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/payment.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/ui/ui.dart';
import '../../tenants/screens/tenants_screen.dart';
import '../payment_math.dart';
import '../widgets/payment_flows.dart';
import '../widgets/payment_ui.dart';
import '../../../core/l10n/l10n.dart';

/// `SCREENS.payments`.
class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key, this.view});

  /// `received`, `pending` or `overdue`.
  final String? view;

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  static const _span = kPaymentMonths;
  static const _per = 30;
  late String _view = widget.view ?? 'received';
  DateTime _month = thisMonth();
  String _method = 'all';
  String _range = 'month';
  String _q = '';
  int _page = 1;

  bool get _isCurrent => _month == thisMonth();
  DateTime get _oldest => addMonths(thisMonth(), -(_span - 1));

  Future<void> _refresh() async {
    ref.invalidate(paymentsProvider);
    ref.invalidate(tenantsProvider);
    await ref.read(paymentsProvider.future);
  }

  void _shift(int d) {
    final m = addMonths(_month, d);
    if (m.isBefore(_oldest) || m.isAfter(thisMonth())) return;
    setState(() {
      _month = m;
      _page = 1;
    });
  }

  Future<void> _filterSheet() async {
    await showHmSheet<void>(
      context,
      title: tr('Filter payments'),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) {
        final c = ctx.c;
        void set(VoidCallback f) {
          setState(f);
          setSheet(() {});
        }

        return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GroupLabel(tr('Date range'), margin: const EdgeInsets.fromLTRB(4, 0, 4, 8)),
          HmSegmented<String>(
            value: _range,
            onChanged: (v) => set(() => _range = v),
            options: [('month', tr('Whole month')), ('7', tr('Last 7 days'))],
          ),
          GroupLabel(tr('Month'), margin: const EdgeInsets.fromLTRB(4, 20, 4, 8)),
          HmList(inSheet: true, inset: 14, children: [
            for (var i = 0; i < _span; i++)
              Builder(builder: (_) {
                final m = addMonths(thisMonth(), -i);
                return HmCheckRow(
                  radio: true,
                  checked: _month == m,
                  onTap: () => set(() {
                    _month = m;
                    _page = 1;
                  }),
                  child: Text('${kFullMonths[m.month - 1]} ${m.year}', style: hmText(15, w: 600, color: c.text)),
                );
              }),
          ]),
          const SizedBox(height: 20),
          HmButton(label: tr('Show results'), block: true, onTap: () => Navigator.of(ctx).pop()),
        ]);
      }),
    );
  }

  Tenant? _tenantFor(Payment p, List<Tenant> ts) => p.tenantId != null
      ? ts.where((t) => t.id == p.tenantId).firstOrNull
      : ts.where((t) => t.name == p.tenantName && t.activeBooking != null && (p.roomNumber.isEmpty || t.activeBooking!.roomNumber == p.roomNumber)).firstOrNull;

  bool _canRecord(Payment p, List<Tenant> ts) => canBePaid(p) && (p.bookingId != null || _tenantFor(p, ts)?.activeBooking != null);

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final async = ref.watch(paymentsProvider);
    final tenantsAsync = ref.watch(tenantsProvider);
    final all = async.valueOrNull ?? const <Payment>[];
    final tenants = tenantsAsync.valueOrNull ?? const <Tenant>[];
    final f = MonthFin(_month, all);
    final noTenants = tenantsAsync.hasValue && tenants.isEmpty && async.hasValue && all.isEmpty;

    if (noTenants) {
      return HmScreen(title: tr('Payments'), onRefresh: _refresh, children: [
        const SizedBox(height: 8),
        EmptyCard(
          kind: 'pay',
          title: tr('No payment history'),
          message: tr('Once you add tenants, their rent dues and payments will appear here.'),
          action: HmButton(label: tr('Add a tenant'), size: BtnSize.md, onTap: () => addTenantFlow(context)),
        ),
      ]);
    }

    Widget hero = HeroCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          HmIconButton(icon: 'left', size: 36, sw: 2, bg: c.glass, onTap: _month == _oldest ? null : () => _shift(-1), semanticLabel: tr('Previous month')),
          Expanded(child: Text('${kFullMonths[_month.month - 1]} ${_month.year}', textAlign: TextAlign.center, style: hmText(15, w: 800, color: c.text))),
          HmIconButton(icon: 'right', size: 36, sw: 2, bg: c.glass, onTap: _isCurrent ? null : () => _shift(1), semanticLabel: tr('Next month')),
        ]),
        const SizedBox(height: 6),
        Text(tr('Collected'), textAlign: TextAlign.center, style: hmText(12.5, w: 600, color: c.text2)),
        Center(child: CountUp(key: ValueKey(_month), value: f.collected, format: (v) => inr(v), style: hmText(36, w: 900, ls: -.02, height: 1.15, color: c.text, tabular: true))),
        Text(tr('{0} expected · {1}% paid', [inr(f.expected), f.pct.round()]), textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
        if (f.forOtherMonths > 0) Text(tr('Includes {0} for other months', [inr(f.forOtherMonths)]), textAlign: TextAlign.center, style: T.xs(context, color: c.text2)),
        if (f.inReview > 0) Text(tr('{0} sent by tenants, for you to check', [inr(f.inReview)]), textAlign: TextAlign.center, style: T.xs(context, color: c.text2)),
        const SizedBox(height: 12),
        StackBar(
          height: 12,
          radius: 6,
          segmentRadius: 6,
          track: c.glass,
          parts: [
            (f.paidShare, c.primaryBtn),
            (f.dueShare, const Color(0xFFEFA43A)),
            (f.overdueShare, const Color(0xFFE0574D)),
          ],
        ),
        const SizedBox(height: 12),
        Grid(columns: 3, gap: 8, children: [
          for (final (k, v, col) in [(tr('Received'), f.collected, c.text), (tr('Pending'), f.due, c.warning), (tr('Overdue'), f.overdue, c.danger)])
            HeroStat(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(k, style: hmText(12.5, w: 600, color: c.text2)),
                Text(inrS(v), style: hmText(15, w: 700, color: col, tabular: true)),
              ]),
            ),
        ]),
      ]),
    );
    hero = Center(child: hero);

    Widget list;
    if (async.isLoading && !async.hasValue) {
      list = const SkeletonList(rows: 6, header: false);
    } else if (async.hasError && !async.hasValue) {
      list = ErrorCard(what: 'payments', onRetry: () => ref.invalidate(paymentsProvider));
    } else if (_view == 'received') {
      list = _received(context, f);
    } else {
      list = _unpaid(context, f, tenants);
    }

    return HmScreen(
      title: tr('Payments'),
      onRefresh: _refresh,
      right: [
        HmIconButton(icon: 'filter', iconSize: 21, onTap: _filterSheet, semanticLabel: tr('Filters')),
        HmIconButton(icon: 'plus', iconSize: 24, sw: 2, onTap: () => recordPaymentFlow(context), semanticLabel: tr('Record payment')),
      ],
      children: [
        FadeInUp(duration: const Duration(milliseconds: 400), child: hero),
        const SizedBox(height: 12),
        HmButton(label: tr('Record payment'), icon: 'plus', iconSw: 2.2, size: BtnSize.md, block: true, onTap: () => recordPaymentFlow(context)),
        const SizedBox(height: 16),
        HmSegmented<String>(
          value: _view,
          onChanged: (v) => setState(() {
            _view = v;
            _page = 1;
          }),
          options: [('received', tr('Received')), ('pending', tr('Pending')), ('overdue', tr('Overdue'))],
        ),
        if (_view == 'received') ...[
          const SizedBox(height: 12),
          HmSearchField(hint: tr('Search name, room or amount'), onChanged: (v) => setState(() {
                _q = v;
                _page = 1;
              })),
          const SizedBox(height: 12),
          HmChips<String>(
            value: _method,
            onChanged: (v) => setState(() {
              _method = v;
              _page = 1;
            }),
            options: [
              ('all', tr('All methods'), null),
              ('upi', tr('UPI'), null),
              ('cash', tr('Cash'), null),
              ('bank_transfer', tr('Bank'), null),
              ('card', tr('Card'), null),
              ('other', tr('Other'), null),
            ],
          ),
        ] else
          const SizedBox(height: 12),
        list,
      ],
    );
  }

  Widget _received(BuildContext context, MonthFin f) {
    final c = context.c;
    var ps = f.settled.toList();
    String? method(Settled e) => e.money == null ? e.bill.paymentMethod : e.money!.paymentMethod;
    // A server that doesn't send the parts of a bill doesn't say on which day
    // they were paid, so these bills come first, under their own heading, and
    // no date filter hides them.
    bool undated(Settled e) => isPartPaid(e.bill) && e.bill.receipts.isEmpty;
    DateTime? when(Settled e) => parseDateTime(e.money?.receivedOn) ?? paymentWhen(e.bill);
    if (_method == 'other') {
      ps = ps.where((e) => !const {'upi', 'cash', 'bank_transfer', 'card'}.contains(method(e))).toList();
    } else if (_method != 'all') {
      ps = ps.where((e) => method(e) == _method).toList();
    }
    final q = _q.trim().toLowerCase();
    if (q.isNotEmpty) {
      ps = ps.where((e) {
        final p = e.bill;
        return [p.tenantName.toLowerCase(), p.roomNumber.toLowerCase(), p.id.toLowerCase(), for (final a in [p.amount, receivedAmount(p), ?e.money?.amount]) a.toStringAsFixed(0)].any((s) => s.contains(q));
      }).toList();
    }
    if (_range == '7') {
      final cut = DateTime.now().subtract(const Duration(days: 7));
      ps = ps.where((e) => undated(e) || (when(e) ?? DateTime(0)).isAfter(cut)).toList();
    }
    ps.sort((a, b) {
      if (undated(a) != undated(b)) return undated(a) ? -1 : 1;
      return (when(b) ?? DateTime(0)).compareTo(when(a) ?? DateTime(0));
    });
    if (ps.isEmpty) {
      return q.isNotEmpty
          ? EmptyCard(kind: 'search', title: tr('No matching payments'), message: tr('No payments match “{0}”.', [_q]))
          : EmptyCard(
              kind: 'pay',
              title: tr('No payments yet'),
              message: tr('Payments you record will show up here with a receipt.'),
              action: HmButton(label: tr('Record payment'), size: BtnSize.sm, onTap: () => recordPaymentFlow(context)),
            );
    }
    final shown = ps.take(_page * _per).toList();
    final today = DateTime.now();
    final groups = <String, List<Settled>>{};
    for (final e in shown) {
      final d = when(e);
      String k;
      if (undated(e)) {
        k = tr('Part-paid bills');
      } else if (d == null) {
        k = tr('Undated');
      } else {
        final dd = DateTime(d.year, d.month, d.day);
        final diff = DateTime(today.year, today.month, today.day).difference(dd).inDays;
        k = diff == 0 ? tr('Today') : diff == 1 ? tr('Yesterday') : '${kShortDays[d.weekday - 1]}, ${dfmt(d)}';
      }
      (groups[k] ??= []).add(e);
    }
    final deposits = settledDeposits(ps);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final e in groups.entries) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Row(children: [
            Expanded(child: Text(e.key.toUpperCase(), style: T.label(context))),
            Text(inr(settledIncome(e.value)), style: hmText(12, color: c.text2, tabular: true)),
          ]),
        ),
        HmList(children: [for (final s in e.value) PayRow(payment: s.bill, money: s.bill.receipts.isEmpty ? null : s.money)]),
      ],
      if (ps.length > shown.length) ...[
        const SizedBox(height: 12),
        HmButton(
          label: tr('Load more'),
          kind: BtnKind.ghost,
          block: true,
          labelWidget: Text.rich(TextSpan(children: [
            TextSpan(text: tr('Load more ')),
            TextSpan(text: tr('({0} older)', [ps.length - shown.length]), style: TextStyle(color: c.text2)),
          ])),
          onTap: () => setState(() => _page++),
        ),
      ] else
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text('${plural(ps.length, 'payment')} · ${inr(settledIncome(ps))}${deposits > 0 ? tr(', plus {0} deposits', [inr(deposits)]) : ''}', textAlign: TextAlign.center, style: T.xs(context, color: c.text2)),
        ),
    ]);
  }

  Widget _unpaid(BuildContext context, MonthFin f, List<Tenant> tenants) {
    final c = context.c;
    final ps = f.items.where((p) => !isPaid(p) && (_view != 'overdue' || isOverdue(p))).toList();
    ps.sort((a, b) => (paymentDue(a) ?? DateTime(0)).compareTo(paymentDue(b) ?? DateTime(0)));
    if (ps.isEmpty) {
      return EmptyCard(kind: 'ok', title: _view == 'overdue' ? tr('No overdue rent') : tr('Everyone has paid'), message: tr('Great work — there’s nothing to collect in this view.'));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
        child: Text(tr('{0} · {1} to collect{2}', [plural(ps.length, 'bill'), inr(leftTotal(ps.where((p) => !isInReview(p)))), ps.any((p) => _canRecord(p, tenants)) ? tr(' · swipe left to record') : '']), style: T.xs(context, color: c.text2)),
      ),
      HmList(children: [
        for (final p in ps)
          Builder(builder: (context) {
            final t = _tenantFor(p, tenants);
            final row = PayRow(payment: p);
            if (!_canRecord(p, tenants)) return row;
            return SwipeRow(actions: [
              SwipeAction(icon: 'rupee', label: tr('Paid'), color: SwipeAction.green, onTap: () {
                closeSwipes();
                recordPaymentFlow(context, tenant: t, bill: p);
              }),
            ], child: row);
          }),
      ]),
    ]);
  }
}
