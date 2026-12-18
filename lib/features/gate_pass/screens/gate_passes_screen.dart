import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/gate_pass.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/gate_pass_ui.dart';

/// Prototype `SCREENS.gatepass`.
class GatePassesScreen extends ConsumerStatefulWidget {
  const GatePassesScreen({super.key});

  @override
  ConsumerState<GatePassesScreen> createState() => _GatePassesScreenState();
}

class _GatePassesScreenState extends ConsumerState<GatePassesScreen> {
  String _f = 'pending';

  static bool _hasMovement(GatePass g) => g.status == 'checked_out' || g.status == 'checked_in' || g.status == 'completed' || g.history.any((h) => h.status == 'checked_out');

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(gatePassesProvider);
    final all = [...?async.valueOrNull]..sort((a, b) => (gpOut(b) ?? DateTime(0)).compareTo(gpOut(a) ?? DateTime(0)));
    int n(String s) => all.where((g) => g.status == s).length;
    final list = _f == 'all' ? all : _f == 'history' ? all.where(_hasMovement).toList() : all.where((g) => g.status == _f).toList();

    Widget body;
    if (async.isLoading && !async.hasValue) {
      body = const SkeletonList(rows: 4, header: false);
    } else if (async.hasError && !async.hasValue) {
      body = ErrorCard(what: 'gate passes', onRetry: () => ref.invalidate(gatePassesProvider));
    } else if (list.isEmpty) {
      body = _f == 'history'
          ? const EmptyCard(kind: 'box', title: 'No entry or exit records', message: 'Scans at the gate will be logged here.')
          : EmptyCard(
              kind: 'ok',
              title: _f == 'pending' ? 'No pending requests' : 'Nothing here',
              message: _f == 'pending' ? 'You’ve reviewed every gate pass request.' : 'Gate passes in this state will appear here.',
            );
    } else if (_f == 'pending') {
      body = Column(children: [
        for (var i = 0; i < list.length; i++) ...[if (i > 0) const SizedBox(height: 10), FadeInUp(delay: staggerDelay(i), child: GatePassCard(gp: list[i]))],
      ]);
    } else if (_f == 'history') {
      body = HmList(children: [for (final g in list) _HistoryRow(gp: g)]);
    } else {
      body = HmList(children: [for (final g in list) GatePassRow(gp: g)]);
    }

    return HmScreen(
      title: 'Gate pass',
      subtitle: async.hasValue ? Text('${n('pending')} awaiting approval · ${n('checked_out')} tenants out now') : null,
      onRefresh: () => ref.refresh(gatePassesProvider.future),
      children: [
        HmChips<String>(
          value: _f,
          onChanged: (v) => setState(() => _f = v),
          options: [
            ('pending', 'Pending', n('pending')),
            ('approved', 'Approved', n('approved')),
            ('rejected', 'Rejected', n('rejected')),
            ('history', 'Entry & exit log', null),
            ('all', 'All', all.length),
          ],
        ),
        const SizedBox(height: 12),
        body,
      ],
    );
  }
}

class _HistoryRow extends ConsumerWidget {
  const _HistoryRow({required this.gp});
  final GatePass gp;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    DateTime? at(String s) {
      for (final h in gp.history) {
        if (h.status == s) return parseDate(h.createdAt);
      }
      return null;
    }

    final out = at('checked_out');
    final back = at('checked_in');
    return HmListItem(
      alignTop: true,
      leading: HmAvatar(name: gp.tenantName, size: 34, fontSize: 12.5),
      titleWidget: Text(gp.tenantName, style: T.liTitle(context)),
      subtitleWidget: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 4),
        Row(children: [
          HmIcon('exit', size: 14, sw: 2, color: c.danger),
          const SizedBox(width: 6),
          Text(out != null ? 'Out ${dtfmt(out)}' : 'Out ${gpWindow(gp)}', style: T.liSub(context)),
        ]),
        Row(children: [
          HmIcon('enter', size: 14, sw: 2, color: c.success),
          const SizedBox(width: 6),
          back != null ? Text('In ${dtfmt(back)}', style: T.liSub(context)) : Text('Not back yet', style: hmText(13, w: 700, color: c.warning)),
        ]),
        if (gp.isLate) Text('Late return', style: hmText(12, w: 600, color: c.danger)),
      ]),
      onTap: () => openGatePass(context, ref, gp),
    );
  }
}
