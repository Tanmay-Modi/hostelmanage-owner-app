import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/ui/ui.dart';
import '../../rooms/widgets/bed_icon.dart';
import 'bed_edit_form_screen.dart';

final _bedDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(bedRepositoryProvider).get(id);
});

class BedDetailScreen extends ConsumerStatefulWidget {
  const BedDetailScreen({super.key, required this.bedId});

  final String bedId;

  @override
  ConsumerState<BedDetailScreen> createState() => _BedDetailScreenState();
}

class _BedDetailScreenState extends ConsumerState<BedDetailScreen> {
  void _refresh() {
    ref.invalidate(_bedDetailProvider(widget.bedId));
    ref.invalidate(bedsProvider);
  }

  Future<void> _assign() async {
    final tenants = await ref.read(tenantsProvider.future);
    final unassigned = tenants.where((t) => !t.hasBooking).toList();
    if (!mounted) return;
    if (unassigned.isEmpty) {
      showToast(context, 'No unassigned tenants. Add a tenant first.', kind: ToastKind.warn);
      return;
    }

    final tenant = await showHmSheet<Tenant>(
      context,
      title: 'Select tenant',
      builder: (ctx) => HmList(inSheet: true, inset: 14, children: [
        for (final t in unassigned)
          Pressable(
            onTap: () => Navigator.of(ctx).pop(t),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Row(children: [
                HmAvatar(name: t.name, size: 40, fontSize: 14),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.name, style: hmText(15, w: 600, color: ctx.c.text)),
                    if ((t.phone ?? '').isNotEmpty) Text(t.phone ?? '', style: T.small(ctx, color: ctx.c.text2)),
                  ]),
                ),
                HmIcon('chevron-right', size: 16, color: ctx.c.text2),
              ]),
            ),
          ),
      ]),
    );
    if (tenant == null || !mounted) return;

    final ok = await runGuarded(context, () => ref.read(bedRepositoryProvider).assign(widget.bedId, tenant.id), success: '${tenant.name} assigned');
    if (ok) _refresh();
  }

  Future<void> _vacate() async {
    final bed = await ref.read(_bedDetailProvider(widget.bedId).future);
    if (!mounted) return;
    final ok = await confirmDialog(context, title: 'Vacate bed?', message: '${bed.activeTenantName ?? 'Tenant'} will be removed from bed ${bed.bedCode}.', ok: 'Vacate', icon: 'log-out', tone: Tone.amber);
    if (!ok || !mounted) return;
    if (await runGuarded(context, () => ref.read(bedRepositoryProvider).vacate(widget.bedId), success: 'Bed vacated')) _refresh();
  }

  Future<void> _transfer() async {
    final beds = await ref.read(availableBedsProvider.future);
    if (!mounted) return;
    if (beds.isEmpty) {
      showToast(context, 'No available beds to transfer into.', kind: ToastKind.warn);
      return;
    }

    final pick = await showHmSheet<Bed>(
      context,
      title: 'Transfer to bed',
      builder: (ctx) => HmList(inSheet: true, inset: 14, children: [
        for (final b in beds)
          Pressable(
            onTap: () => Navigator.of(ctx).pop(b),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Row(children: [
                const BedDot(status: 'available', size: 40, radius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Room ${b.roomNumber} · ${b.bedCode}', style: hmText(15, w: 600, color: ctx.c.text)),
                    Text(inr(b.monthlyRent), style: T.small(ctx, color: ctx.c.text2)),
                  ]),
                ),
                HmIcon('chevron-right', size: 16, color: ctx.c.text2),
              ]),
            ),
          ),
      ]),
    );
    if (pick == null || !mounted) return;

    final providers = context.providers;
    final ok = await runGuarded(context, () => ref.read(bedRepositoryProvider).transfer(widget.bedId, pick.id), success: 'Transferred to ${pick.bedCode}');
    if (ok) {
      providers.invalidate(availableBedsProvider);
      _refresh();
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDialog(context, title: 'Delete bed?', message: 'This cannot be undone.', ok: 'Delete', icon: 'trash');
    if (!confirmed || !mounted) return;
    final ok = await runGuarded(context, () => ref.read(bedRepositoryProvider).delete(widget.bedId), success: 'Bed deleted');
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_bedDetailProvider(widget.bedId));
    final bed = async.valueOrNull;
    return HmScreen(
      title: bed == null ? 'Bed' : 'Bed ${bed.bedCode}',
      large: false,
      right: [HmIconButton(icon: 'edit', semanticLabel: 'Edit bed', onTap: bed == null ? null : () async {
        final saved = await Navigator.of(context).push<bool>(
          HmPageRoute(hideTabBar: true, builder: (_) => BedEditFormScreen(bed: bed)),
        );
        if (saved == true) _refresh();
      })],
      onRefresh: () async {
        ref.invalidate(_bedDetailProvider(widget.bedId));
        await ref.read(_bedDetailProvider(widget.bedId).future);
      },
      children: [
        if (bed != null)
          ..._body(context, bed)
        else if (async.hasError)
          ErrorCard(what: 'bed', onRetry: () => ref.invalidate(_bedDetailProvider(widget.bedId)))
        else
          const SkeletonList(rows: 3, header: false),
      ],
    );
  }

  List<Widget> _body(BuildContext context, Bed bed) {
    final c = context.c;
    final occupied = bed.status == 'occupied';
    final available = bed.status == 'available';
    return [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Room ${bed.roomNumber}', style: T.small(context, color: c.text2)),
            Padding(padding: const EdgeInsets.only(top: 2), child: Text('Bed ${bed.bedCode}', style: T.largeTitle(context))),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(inr(bed.monthlyRent), style: T.moneyL(context)),
          Text('per month', style: T.xs(context, color: c.text2)),
        ]),
      ]),
      const SizedBox(height: 12),
      Wrap(spacing: 6, runSpacing: 6, children: [
        HmBadge(
          bed.status?.replaceFirst(bed.status![0], bed.status![0].toUpperCase()) ?? 'Unknown',
          tone: occupied ? Tone.green : available ? Tone.blue : Tone.slate,
          icon: occupied ? 'user' : available ? 'check' : 'wrench',
        ),
      ]),
      if (occupied && bed.activeTenantName != null) ...[
        const SectionHeader('Current tenant'),
        HmCard(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              HmAvatar(name: bed.activeTenantName!, size: 44, fontSize: 15),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(bed.activeTenantName!, style: hmText(16, w: 600, color: c.text)),
                  const SizedBox(height: 2),
                  Text('Occupying this bed', style: T.small(context, color: c.text2)),
                ]),
              ),
            ]),
          ),
        ),
      ],
      if ((bed.notes ?? '').isNotEmpty) ...[
        const SectionHeader('Notes'),
        HmCard(child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(bed.notes!, style: hmText(14.5, w: 500, color: c.text)),
        )),
      ],
      const SizedBox(height: 24),
      if (available)
        HmButton(label: 'Assign tenant', icon: 'user-plus', block: true, onTap: _assign)
      else if (occupied) ...[
        HmButton(label: 'Transfer to another bed', icon: 'repeat', block: true, kind: BtnKind.soft, onTap: _transfer),
        const SizedBox(height: 10),
        HmButton(label: 'Vacate bed', icon: 'log-out', block: true, kind: BtnKind.ghost, onTap: _vacate),
      ],
      const SizedBox(height: 10),
      HmButton(label: 'Delete bed', icon: 'trash', kind: BtnKind.danger, block: true, onTap: _delete),
    ];
  }
}
