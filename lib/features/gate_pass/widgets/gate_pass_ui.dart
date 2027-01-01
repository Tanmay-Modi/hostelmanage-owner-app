import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/gate_pass.dart';
import '../../../shared/ui/ui.dart';
import '../screens/gate_pass_detail_screen.dart';
import '../../../core/l10n/l10n.dart';

DateTime? gpOut(GatePass g) => parseDateTime(g.exitDate, g.exitTime);
DateTime? gpIn(GatePass g) => parseDateTime(g.expectedReturnDate, g.expectedReturnTime);

/// `gpWindow()` — "14 Dec, 7:00 PM – 11:00 PM" or "14 Dec 7:00 PM → 15 Dec 9:00 AM".
String gpWindow(GatePass g) {
  final o = gpOut(g), i = gpIn(g);
  if (o == null) return '${g.exitDate} ${g.exitTime}'.trim();
  if (i == null) return '${dfmt(o)}, ${tfmt(o)}';
  final same = o.year == i.year && o.month == i.month && o.day == i.day;
  return same ? '${dfmt(o)}, ${tfmt(o)} – ${tfmt(i)}' : '${dfmt(o)} ${tfmt(o)} → ${dfmt(i)} ${tfmt(i)}';
}

/// `GP_IC` — icon by pass type.
String gpIcon(GatePass g) {
  final t = '${g.type} ${g.typeLabel}'.toLowerCase();
  if (t.contains('late')) return 'clock';
  if (t.contains('night')) return 'moon';
  if (t.contains('home') || t.contains('weekend')) return 'home';
  if (t.contains('medical')) return 'help';
  return 'qr';
}

void _refreshGatePasses(WidgetRef ref) => ref.invalidate(gatePassesProvider);

Future<void> approveGatePass(BuildContext context, WidgetRef ref, GatePass g) async {
  final ok = await runGuarded(context, () => ref.read(gatePassRepositoryProvider).approve(g.id, notifyWhatsapp: true), success: tr('Gate pass approved'));
  if (ok) _refreshGatePasses(ref);
}

Future<bool> rejectGatePass(BuildContext context, WidgetRef ref, GatePass g) async {
  final remark = await showHmSheet<String>(context, title: tr('Reject gate pass'), builder: (_) => const _RejectSheet());
  if (remark == null || !context.mounted) return false;
  final ok = await runGuarded(context, () => ref.read(gatePassRepositoryProvider).reject(g.id, remark, notifyWhatsapp: true));
  if (ok) {
    _refreshGatePasses(ref);
    if (context.mounted) showToast(context, tr('Gate pass rejected'), kind: ToastKind.info);
  }
  return ok;
}

class _RejectSheet extends StatefulWidget {
  const _RejectSheet();
  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  static const reasons = ['Guardian consent not received', 'Requested too late', 'Exams / curfew this week', 'Other'];
  int _sel = 0;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(tr('The tenant will see this reason.'), style: T.small(context, color: c.text2))),
      HmList(inSheet: true, inset: 14, children: [
        for (var i = 0; i < reasons.length; i++)
          HmCheckRow(radio: true, checked: _sel == i, onTap: () => setState(() => _sel = i), child: Text(tr(reasons[i]), style: T.body(context))),
      ]),
      const SizedBox(height: 12),
      HmField(label: tr('Note (optional)'), hint: tr('Add a short note'), controller: _note, inSheet: true),
      const SizedBox(height: 20),
      HmButton(
        label: tr('Reject request'),
        kind: BtnKind.dangerSolid,
        block: true,
        onTap: () {
          final n = _note.text.trim();
          final r = reasons[_sel];
          Navigator.of(context).pop(n.isEmpty ? r : '$r — $n');
        },
      ),
    ]);
  }
}

/// `gpCard()` — pending request card with inline Reject / Approve.
class GatePassCard extends ConsumerStatefulWidget {
  const GatePassCard({super.key, required this.gp});
  final GatePass gp;
  @override
  ConsumerState<GatePassCard> createState() => _GatePassCardState();
}

class _GatePassCardState extends ConsumerState<GatePassCard> {
  bool _busy = false;

  Future<void> _do(Future<void> Function() f) async {
    setState(() => _busy = true);
    await f();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final g = widget.gp;
    final created = parseDate(g.createdAt);
    return HmCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Pressable(
          scale: 1,
          onTap: () => openGatePass(context, ref, g),
          child: Row(children: [
            HmAvatar(name: g.tenantName, size: 34, fontSize: 12.5),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(g.tenantName, style: hmText(15, w: 600, height: 1.3, color: c.text)),
                Text(tr('Room {0} · {1}', [g.roomNumber, tr(g.typeLabel)]), style: T.small(context, color: c.text2)),
              ]),
            ),
            if (created != null) Text(ago(created), style: T.xs(context, color: c.text2)),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: c.card2, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            HmIcon(gpIcon(g), size: 16, color: c.violet),
            const SizedBox(width: 8),
            Expanded(child: Text(gpWindow(g), style: T.small(context))),
          ]),
        ),
        if ((g.reason ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 10, 2, 12),
            child: Text('“${g.reason}”', style: T.small(context, color: c.text2)),
          )
        else
          const SizedBox(height: 12),
        BtnRow(children: [
          HmButton(label: tr('Reject'), icon: 'x', iconSw: 2.2, kind: BtnKind.danger, size: BtnSize.sm, disabled: _busy, onTap: () => _do(() => rejectGatePass(context, ref, g))),
          HmButton(label: tr('Approve'), icon: 'check', iconSw: 2.4, kind: BtnKind.success, size: BtnSize.sm, loading: _busy, onTap: () => _do(() => approveGatePass(context, ref, g))),
        ]),
      ]),
    );
  }
}

Future<void> openGatePass(BuildContext context, WidgetRef ref, GatePass g) async {
  final providers = context.providers;
  await hmPush(context, GatePassDetailScreen(gatePassId: g.id));
  providers.invalidate(gatePassesProvider);
}

/// `gpRow()` — list row with status badge and late-return flag.
class GatePassRow extends ConsumerWidget {
  const GatePassRow({super.key, required this.gp});
  final GatePass gp;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    return HmListItem(
      leading: HmAvatar(name: gp.tenantName, size: 34, fontSize: 12.5),
      title: gp.tenantName,
      subtitle: '${tr(gp.typeLabel)} · ${gpWindow(gp)}',
      trailing: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        StatusBadge(gp.status == 'pending' ? 'gp_pending' : gp.status, label: gp.status == 'pending' ? tr('Pending') : (gp.statusLabel.isEmpty ? null : tr(gp.statusLabel))),
        if (gp.isLate) ...[
          const SizedBox(height: 4),
          Text(tr('Late return'), style: hmText(12, w: 600, color: c.danger)),
        ],
      ]),
      onTap: () => openGatePass(context, ref, gp),
    );
  }
}
