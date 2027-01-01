import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/gate_pass.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/gate_pass_ui.dart';
import '../../../core/l10n/l10n.dart';

final _gatePassDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(gatePassRepositoryProvider).get(id);
});

/// Prototype `SCREENS.gatepassDetail`.
class GatePassDetailScreen extends ConsumerStatefulWidget {
  const GatePassDetailScreen({super.key, required this.gatePassId});

  final String gatePassId;

  @override
  ConsumerState<GatePassDetailScreen> createState() => _GatePassDetailScreenState();
}

class _GatePassDetailScreenState extends ConsumerState<GatePassDetailScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String success) async {
    final providers = context.providers;
    setState(() => _busy = true);
    final ok = await runGuarded(context, action, success: success);
    if (ok) {
      providers.invalidate(_gatePassDetailProvider(widget.gatePassId));
      providers.invalidate(gatePassesProvider);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_gatePassDetailProvider(widget.gatePassId));
    final g = async.valueOrNull;
    return HmScreen(
      title: tr('Gate pass'),
      large: false,
      backLabel: tr('Gate pass'),
      onRefresh: () => ref.refresh(_gatePassDetailProvider(widget.gatePassId).future),
      children: [
        if (g != null)
          ..._body(context, g)
        else if (async.hasError)
          ErrorCard(what: 'gate pass', onRetry: () => ref.invalidate(_gatePassDetailProvider(widget.gatePassId)))
        else
          const SkeletonList(rows: 3, header: false),
      ],
    );
  }

  List<Widget> _body(BuildContext context, GatePass g) {
    final c = context.c;
    final st = switch (g.status) {
      'pending' => (Tone.amber, 'clock', tr('Awaiting your approval')),
      'approved' => (Tone.green, 'checkCircle', tr('Approved')),
      'rejected' => (Tone.red, 'xCircle', tr('Rejected')),
      'checked_out' => (Tone.violet, 'exit', tr('Out of the hostel')),
      'checked_in' || 'completed' => (Tone.green, 'enter', tr('Returned')),
      _ => (Tone.slate, 'qr', tr(g.statusLabel)),
    };
    final o = gpOut(g), i = gpIn(g), created = parseDate(g.createdAt);
    DateTime? hist(String s) {
      for (final h in g.history) {
        if (h.status == s) return parseDate(h.createdAt);
      }
      return null;
    }

    final actualOut = hist('checked_out');
    final actualIn = hist('checked_in');

    return [
      HmCard(
        child: Column(children: [
          HmTile(icon: st.$2, tone: st.$1, size: 52, iconSize: 24),
          const SizedBox(height: 8),
          Text(st.$3, textAlign: TextAlign.center, style: hmText(18, w: 700, color: c.text)),
          Text(tr(g.typeLabel), textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
          if ((g.status == 'approved' || g.status == 'checked_out') && (g.qrDataUri ?? '').isNotEmpty) ...[
            const SizedBox(height: 16),
            DataUriQr(dataUri: g.qrDataUri!),
            const SizedBox(height: 8),
            Text(tr('Tenant shows this QR at the gate'), style: T.xs(context, color: c.text2)),
          ],
          if (g.status == 'rejected' && (g.remarks ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(tr('Reason: {0}', [g.remarks]), textAlign: TextAlign.center, style: T.small(context, color: c.danger)),
          ],
        ]),
      ),
      const SizedBox(height: 12),
      HmCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            HmAvatar(name: g.tenantName),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(g.tenantName, style: hmText(15, w: 700, color: c.text)),
                Text([tr('Room {0}', [g.roomNumber]), if ((g.phoneNumber ?? '').isNotEmpty) fmtPhone(g.phoneNumber!)].join(' · '), style: T.small(context, color: c.text2)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          KvList([
            (tr('Leaving'), o != null ? dtfmt(o) : '${g.exitDate} ${g.exitTime}'),
            if (i != null) (tr('Returning'), dtfmt(i)),
            if ((g.reason ?? '').isNotEmpty) (tr('Reason'), Text(g.reason!, textAlign: TextAlign.right, style: hmText(14.5, w: 500, color: c.text))),
            if ((g.notes ?? '').isNotEmpty) (tr('Notes'), g.notes),
            if (created != null) (tr('Requested'), dtfmt(created)),
          ]),
        ]),
      ),
      if (actualOut != null) ...[
        SectionHeader(tr('Entry & exit')),
        HmCard(
          child: Timeline(items: [
            TimelineItem(icon: 'exit', tone: Tone.red, title: Text(tr('Left the hostel'), style: hmText(14, w: 600, color: c.text)), sub: Text(dtfmt(actualOut), style: T.small(context, color: c.text2))),
            TimelineItem(
              icon: 'enter',
              tone: actualIn != null ? Tone.green : Tone.slate,
              title: Text(actualIn != null ? tr('Returned') : tr('Not returned yet'), style: hmText(14, w: 600, color: c.text)),
              sub: Text.rich(TextSpan(children: [
                TextSpan(text: actualIn != null ? dtfmt(actualIn) : (i != null ? tr('Expected by {0}', [dtfmt(i)]) : '')),
                if (g.isLate) TextSpan(text: tr(' · Late return'), style: TextStyle(color: c.danger)),
              ]), style: T.small(context, color: c.text2)),
            ),
          ]),
        ),
      ],
      const SizedBox(height: 20),
      if (g.status == 'pending')
        BtnRow(children: [
          HmButton(label: tr('Reject'), kind: BtnKind.danger, disabled: _busy, onTap: () async {
            final providers = context.providers;
            setState(() => _busy = true);
            final ok = await rejectGatePass(context, ref, g);
            if (ok) providers.invalidate(_gatePassDetailProvider(widget.gatePassId));
            if (mounted) setState(() => _busy = false);
          }),
          HmButton(label: tr('Approve'), kind: BtnKind.success, loading: _busy, onTap: () => _run(() => ref.read(gatePassRepositoryProvider).approve(g.id, notifyWhatsapp: true), tr('Gate pass approved'))),
        ])
      else if (g.status == 'approved')
        HmButton(label: tr('Record exit at gate'), icon: 'exit', kind: BtnKind.ghost, block: true, loading: _busy, onTap: () => _run(() => ref.read(gatePassRepositoryProvider).checkout(g.id), tr('Exit recorded')))
      else if (g.status == 'checked_out')
        HmButton(label: tr('Record return'), icon: 'enter', kind: BtnKind.primary, block: true, loading: _busy, onTap: () => _run(() => ref.read(gatePassRepositoryProvider).checkin(g.id), tr('Return recorded'))),
    ];
  }
}
