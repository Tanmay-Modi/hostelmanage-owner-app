import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../tenants/screens/check_out_screen.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/bed.dart';
import '../../../shared/ui/ui.dart';
import '../../rooms/widgets/bed_icon.dart';
import '../widgets/fill_bed.dart';
import 'bed_edit_form_screen.dart';
import '../../../core/l10n/l10n.dart';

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
    refreshOccupancy(context.providers);
  }

  Future<void> _fill(Future<bool> Function(BuildContext, Bed) how) async {
    final bed = await ref.read(_bedDetailProvider(widget.bedId).future);
    if (!mounted) return;
    await how(context, bed);
    if (mounted) _refresh();
  }

  Future<void> _vacate() async {
    final bed = await ref.read(_bedDetailProvider(widget.bedId).future);
    if (!mounted) return;
    if (bed.activeBookingId != null) {
      final saved = await checkOutFlow(context, bookingId: bed.activeBookingId!, tenantId: bed.activeTenantId ?? '', tenantName: bed.activeTenantName ?? tr('Tenant'), roomNumber: bed.roomNumber);
      if (saved && mounted) _refresh();
      return;
    }
    final ok = await confirmDialog(context, title: tr('Vacate bed?'), message: tr('{0} will be removed from bed {1}.', [bed.activeTenantName ?? tr('Tenant'), bed.bedCode]), ok: tr('Vacate'), icon: 'log-out', tone: Tone.amber);
    if (!ok || !mounted) return;
    if (await runGuarded(context, () => ref.read(bedRepositoryProvider).vacate(widget.bedId), success: tr('Bed vacated')) && mounted) _refresh();
  }

  Future<void> _transfer() async {
    final beds = await ref.read(availableBedsProvider.future);
    if (!mounted) return;
    if (beds.isEmpty) {
      showToast(context, tr('No available beds to transfer into.'), kind: ToastKind.warn);
      return;
    }

    final pick = await showHmSheet<Bed>(
      context,
      title: tr('Transfer to bed'),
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
                    Text(tr('Room {0} · {1}', [b.roomNumber, b.bedCode]), style: hmText(15, w: 600, color: ctx.c.text)),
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
    final ok = await runGuarded(context, () => ref.read(bedRepositoryProvider).transfer(widget.bedId, pick.id), success: tr('Transferred to {0}', [pick.bedCode]));
    if (ok) {
      refreshOccupancy(providers);
      if (mounted) _refresh();
    }
  }

  Future<void> _delete() async {
    final confirmed = await confirmDialog(context, title: tr('Delete bed?'), message: tr('This cannot be undone.'), ok: tr('Delete'), icon: 'trash');
    if (!confirmed || !mounted) return;
    final ok = await runGuarded(context, () => ref.read(bedRepositoryProvider).delete(widget.bedId), success: tr('Bed deleted'));
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_bedDetailProvider(widget.bedId));
    final bed = async.valueOrNull;
    return HmScreen(
      title: bed == null ? tr('Bed') : tr('Bed {0}', [bed.bedCode]),
      large: false,
      right: [HmIconButton(icon: 'edit', semanticLabel: tr('Edit bed'), onTap: bed == null ? null : () async {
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
            Text(tr('Room {0}', [bed.roomNumber]), style: T.small(context, color: c.text2)),
            Padding(padding: const EdgeInsets.only(top: 2), child: Text(tr('Bed {0}', [bed.bedCode]), style: T.largeTitle(context))),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(inr(bed.monthlyRent), style: T.moneyL(context)),
          Text(tr('per month'), style: T.xs(context, color: c.text2)),
        ]),
      ]),
      const SizedBox(height: 12),
      Wrap(spacing: 6, runSpacing: 6, children: [
        HmBadge(
          bed.status?.replaceFirst(bed.status![0], bed.status![0].toUpperCase()) ?? tr('Unknown'),
          tone: occupied ? Tone.green : available ? Tone.blue : Tone.slate,
          icon: occupied ? 'user' : available ? 'check' : 'wrench',
        ),
      ]),
      if (occupied && bed.activeTenantName != null) ...[
        SectionHeader(tr('Current tenant')),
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
                  Text(tr('Occupying this bed'), style: T.small(context, color: c.text2)),
                ]),
              ),
            ]),
          ),
        ),
      ],
      if ((bed.notes ?? '').isNotEmpty) ...[
        SectionHeader(tr('Notes')),
        HmCard(child: Padding(
          padding: const EdgeInsets.all(14),
          child: Text(bed.notes!, style: hmText(14.5, w: 500, color: c.text)),
        )),
      ],
      const SizedBox(height: 24),
      if (available) ...[
        HmButton(label: tr('Assign existing tenant'), icon: 'users', block: true, onTap: () => _fill(assignExistingTenant)),
        const SizedBox(height: 10),
        HmButton(label: tr('Add new tenant'), icon: 'userPlus', block: true, kind: BtnKind.soft, onTap: () => _fill(addTenantToBed)),
      ] else if (occupied) ...[
        HmButton(label: tr('Transfer to another bed'), icon: 'repeat', block: true, kind: BtnKind.soft, onTap: _transfer),
        const SizedBox(height: 10),
        HmButton(label: tr('Check out tenant'), icon: 'log-out', block: true, kind: BtnKind.ghost, onTap: _vacate),
      ],
      const SizedBox(height: 10),
      HmButton(label: tr('Delete bed'), icon: 'trash', kind: BtnKind.danger, block: true, onTap: _delete),
    ];
  }
}
