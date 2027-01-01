import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../payments/payment_math.dart';
import '../../../core/l10n/l10n.dart';

/// `SCREENS.reports` — summary tiles from `/pg/reports` and the month-wise
/// collection chart from the payment records. (PDF downloads are not offered:
/// the API has no report-export endpoint.)
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  static num _n(Object? v) => v is num ? v : num.tryParse('$v') ?? 0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final async = ref.watch(propertyReportProvider);
    final payments = ref.watch(paymentsProvider).valueOrNull;
    final report = async.valueOrNull;
    final mon = payments == null ? null : lastMonths(payments);
    final first = mon?.first.month;
    final last = mon?.last.month;

    Widget tile(String label, String value, {Color? color}) => FinTile(children: [
          Text(label.toUpperCase(), style: T.label(context)),
          Text(value, style: T.moneyL(context, color: color)),
        ]);

    final children = <Widget>[];
    if (report == null && async.hasError) {
      children.add(ErrorCard(what: 'reports', onRetry: () => ref.invalidate(propertyReportProvider)));
    } else if (async.isLoading && !async.hasValue) {
      children.add(const SkeletonList(rows: 4, header: false));
    } else if (report == null) {
      children.add(EmptyCard(kind: 'chart', title: tr('No property found'), message: tr('Reports appear once your hostel is set up.')));
    } else {
      final o = report.occupancy, r = report.revenue, p = report.profit, pay = report.payments, cm = report.complaints;
      children.addAll([
        Grid(columns: 2, gap: 10, children: [
          tile(tr('Collected (6 mo)'), mon == null ? '—' : inrS(mon.fold<double>(0, (s, m) => s + m.collected))),
          tile(tr('Occupancy'), '${_n(o['occupancy_rate'])}%'),
          tile(tr('Rent collected'), inrS(_n(r['rent_collected'])), color: c.success),
          tile(tr('Pending rent'), inrS(_n(r['pending_rent'])), color: c.warning),
          tile(tr('Net profit'), inrS(_n(p['net_profit'])), color: _n(p['net_profit']) < 0 ? c.danger : c.success),
          tile(tr('Expenses'), inrS(_n(p['total_expenses']))),
          tile(tr('Occupied beds'), '${_n(o['occupied_beds'])}/${_n(o['total_beds'])}'),
          tile(tr('Unpaid tenants'), '${_n(pay['unpaid_tenants'])}'),
        ]),
        const SizedBox(height: 12),
        HmCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(tr('Rent collected by month'), style: hmText(15, w: 600, color: c.text)),
            Text(tr('Tap a bar for details'), style: T.xs(context, color: c.text2)),
            const SizedBox(height: 12),
            if (mon == null)
              const Skeleton(height: 150, radius: 16)
            else ...[
              HmBarChart(
                highlight: mon.length - 1,
                fmt: (v) => inrS(v),
                data: [for (final m in mon) ChartPoint(kMonths[m.month.month - 1], m.collected, secondary: m.expected)],
              ),
              ChartLegend(items: [(c.primaryBtn, tr('Collected'), false), (c.sunken, tr('Expected'), true)]),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        HmCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(tr('Complaints'), style: hmText(15, w: 600, color: c.text)),
            const SizedBox(height: 4),
            KvList([
              for (final e in cm.entries.where((e) => e.value is num)) (e.key.replaceAll('_', ' ').replaceFirstMapped(RegExp('^.'), (m) => m[0]!.toUpperCase()), '${e.value}'),
            ]),
          ]),
        ),
        if (report.periodFrom.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(tr('Report period {0} – {1}', [dstr(report.periodFrom, year: true), dstr(report.periodTo, year: true)]), textAlign: TextAlign.center, style: T.xs(context, color: c.text2)),
        ],
      ]);
    }

    return HmScreen(
      title: tr('Reports'),
      hideTabBar: true,
      subtitle: first == null ? null : Text('${kFullMonths[first.month - 1]} – ${kFullMonths[last!.month - 1]} ${last.year}'),
      onRefresh: () async {
        ref.invalidate(propertyReportProvider);
        ref.invalidate(paymentsProvider);
        await ref.read(propertyReportProvider.future);
      },
      children: children,
    );
  }
}

