import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/room.dart';
import '../../../shared/ui/ui.dart';
import '../../beds/screens/bed_detail_screen.dart';
import '../../beds/widgets/fill_bed.dart';
import '../widgets/bed_icon.dart';
import 'room_form_dialog.dart';
import 'rooms_screen.dart';
import '../../../core/l10n/l10n.dart';

final _roomDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(roomRepositoryProvider).get(id);
});

/// Prototype `SCREENS.room`.
class RoomDetailScreen extends ConsumerStatefulWidget {
  const RoomDetailScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends ConsumerState<RoomDetailScreen> {
  void _refresh() {
    ref.invalidate(_roomDetailProvider(widget.roomId));
    ref.invalidate(roomsProvider);
    ref.invalidate(bedsProvider);
  }

  Future<void> _edit() async {
    final room = await ref.read(_roomDetailProvider(widget.roomId).future);
    if (!mounted) return;
    final providers = context.providers;
    final allBeds = ref.read(bedsProvider).valueOrNull ?? const <Bed>[];
    final currentBeds = bedsOf(room, allBeds);
    String? bedMsg;
    final saved = await showRoomFormDialog(context, existing: room, onSubmit: (result) async {
      await providers.read(roomRepositoryProvider).update(
            id: widget.roomId,
            propertyId: room.propertyId!,
            roomNumber: result.roomNumber,
            type: result.type,
            monthlyRent: result.monthlyRent,
            securityDeposit: result.securityDeposit,
            floor: result.floor,
            // Not on the form, so it stays as it is; an emptied note is removed.
            amenities: room.amenities,
            description: result.description ?? ((room.description ?? '').isEmpty ? null : ''),
            isAc: result.isAc,
          );
      final expectedBeds = switch (result.type) { 'single' => 1, 'double' => 2, 'triple' => 3, _ => 4 };
      final missing = expectedBeds - currentBeds.length;
      if (missing > 0) {
        try {
          final bedRepo = providers.read(bedRepositoryProvider);
          final existingCodes = currentBeds.map((b) => b.bedCode).toSet();
          final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
          var created = 0;
          for (var i = 0; i < letters.length && created < missing; i++) {
            final code = '${result.roomNumber}-${letters[i]}';
            if (!existingCodes.contains(code)) {
              await bedRepo.create(roomId: widget.roomId, bedCode: code);
              created++;
            }
          }
          bedMsg = tr('{0} bed{1} added', [created, created > 1 ? 's' : '']);
        } catch (_) {
          bedMsg = tr('Room saved but could not add beds');
        }
      }
    });
    if (!saved || !mounted) return;
    _refresh();
    showToast(context, bedMsg != null ? tr('Room updated · {0}', [bedMsg]) : tr('Room updated'));
  }

  Future<void> _setMaintenance() async {
    final ok = await confirmDialog(context, title: tr('Mark under maintenance?'), message: tr('The room won’t be offered to new tenants until it’s available again.'), ok: tr('Mark'), icon: 'wrench', tone: Tone.amber, danger: false);
    if (!ok || !mounted) return;
    if (await runGuarded(context, () => ref.read(roomRepositoryProvider).setMaintenance(widget.roomId), success: tr('Room marked under maintenance'))) _refresh();
  }

  Future<void> _endMaintenance() async {
    if (await runGuarded(context, () => ref.read(roomRepositoryProvider).endMaintenance(widget.roomId), success: tr('Room is available again'))) _refresh();
  }

  Future<void> _delete() async {
    final providers = context.providers;
    final confirmed = await confirmDialog(context, title: tr('Delete room?'), message: tr('This also removes its beds. This cannot be undone.'), ok: tr('Delete'), icon: 'trash');
    if (!confirmed || !mounted) return;
    final ok = await runGuarded(context, () => ref.read(roomRepositoryProvider).delete(widget.roomId), success: tr('Room deleted'));
    if (ok) {
      providers.invalidate(roomsProvider);
      providers.invalidate(bedsProvider);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_roomDetailProvider(widget.roomId));
    final room = async.valueOrNull;
    final beds = ref.watch(bedsProvider).valueOrNull ?? const <Bed>[];
    return HmScreen(
      title: room == null ? tr('Room') : tr('Room {0}', [room.roomNumber]),
      large: false,
      backLabel: tr('Rooms'),
      right: [HmIconButton(icon: 'edit', semanticLabel: tr('Edit room'), onTap: room == null ? null : _edit)],
      onRefresh: () async {
        ref.invalidate(bedsProvider);
        ref.invalidate(_roomDetailProvider(widget.roomId));
        await ref.read(_roomDetailProvider(widget.roomId).future);
      },
      children: [
        if (room != null)
          ..._body(context, room, bedsOf(room, beds))
        else if (async.hasError)
          ErrorCard(what: 'room', onRetry: () => ref.invalidate(_roomDetailProvider(widget.roomId)))
        else
          const SkeletonList(rows: 3, header: false),
      ],
    );
  }

  List<Widget> _body(BuildContext context, Room r, List<Bed> beds) {
    final c = context.c;
    final occ = beds.where((b) => b.status == 'occupied').toList();
    final cap = beds.isNotEmpty ? beds.length : r.capacity;
    final income = occ.fold<double>(0, (s, b) => s + (b.monthlyRent > 0 ? b.monthlyRent : r.monthlyRent));
    return [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(floorLabel(r.floor), style: T.small(context, color: c.text2)),
            Padding(padding: const EdgeInsets.only(top: 2), child: Text(tr('Room {0}', [r.roomNumber]), style: T.largeTitle(context))),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(inr(r.monthlyRent), style: T.moneyL(context)),
          Text(tr('per bed / month'), style: T.xs(context, color: c.text2)),
        ]),
      ]),
      const SizedBox(height: 12),
      Wrap(spacing: 6, runSpacing: 6, children: [
        HmBadge(tr('{0} sharing', [tr(r.typeLabel)]), tone: Tone.indigo, icon: 'users'),
        r.isAc ? HmBadge(tr('AC'), tone: Tone.blue, icon: 'snow') : HmBadge(tr('Non-AC'), tone: Tone.slate),
        HmBadge(tr('{0}/{1} occupied', [occ.length, cap]), tone: occ.length == cap ? Tone.green : Tone.amber),
        if (r.status == 'maintenance') HmBadge(tr('Under maintenance'), tone: Tone.slate, icon: 'wrench'),
      ]),
      SectionHeader(tr('Bed layout'), trailing: Text(tr('{0} free · tap a bed', [beds.where((b) => b.status == 'available').length]), style: T.small(context, color: c.text2))),
      if (beds.isEmpty)
        EmptyCard(kind: 'room', title: tr('No beds yet'), message: tr('Beds added to this room will appear here.'))
      else ...[
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: c.card2, borderRadius: BorderRadius.circular(30), border: Border.all(color: c.border)),
          child: Stack(clipBehavior: Clip.none, children: [
            Grid(columns: 2, gap: 12, children: [for (final b in beds) _BedSlot(bed: b, onChanged: _refresh)]),
            Positioned(
              bottom: -17,
              left: 0,
              right: 0,
              child: Center(
                child: Container(width: 56, height: 6, decoration: BoxDecoration(color: c.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(3)))),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          HmIcon('door', size: 13, sw: 2, color: c.text2),
          const SizedBox(width: 6),
          Text(tr('Entrance'), style: T.xs(context, color: c.text2)),
        ]),
      ],
      SectionHeader(tr('Room details')),
      HmCard(
        child: KvList([
          (tr('Monthly income'), inr(income)),
          (tr('Potential at full occupancy'), inr(r.monthlyRent * cap)),
          if ((r.securityDeposit ?? 0) > 0) (tr('Security deposit'), inr(r.securityDeposit!)),
          if (r.amenities != null && r.amenities!.isNotEmpty) (tr('Amenities'), r.amenities!.join(' · ')),
          if ((r.description ?? '').isNotEmpty) (tr('Notes'), Text(r.description!, textAlign: TextAlign.right, style: hmText(14.5, w: 500, color: c.text))),
        ]),
      ),
      const SizedBox(height: 20),
      if (r.status == 'maintenance')
        HmButton(label: tr('End maintenance'), icon: 'check', kind: BtnKind.soft, block: true, onTap: _endMaintenance)
      else
        HmButton(label: tr('Mark under maintenance'), icon: 'wrench', kind: BtnKind.ghost, block: true, onTap: _setMaintenance),
      const SizedBox(height: 10),
      HmButton(label: tr('Delete room'), icon: 'trash', kind: BtnKind.danger, block: true, onTap: _delete),
    ];
  }
}

/// `.bed-slot` — occupied / available / maintenance tile in the bed plan.
class _BedSlot extends StatelessWidget {
  const _BedSlot({required this.bed, required this.onChanged});
  final Bed bed;
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = bed.status;
    final label = tr('BED {0}', [bed.bedCode]).toUpperCase();
    Widget content;
    BoxDecoration deco;
    Widget? painter;
    switch (s) {
      case 'occupied':
        deco = BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(22), boxShadow: c.sh1);
        content = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          HmAvatar(name: bed.activeTenantName ?? '?', size: 34, fontSize: 12.5),
          const SizedBox(height: 8),
          Text(bed.activeTenantName ?? tr('Occupied'), maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(13, w: 700, color: c.text)),
          Text(inr(bed.monthlyRent), style: T.xs(context, color: c.text2)),
        ]);
      case 'available':
        deco = BoxDecoration(color: c.successSoft, borderRadius: BorderRadius.circular(22));
        content = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          const HmTile(icon: 'plus', tone: Tone.green, size: 36, iconSize: 17),
          const SizedBox(height: 8),
          Text(tr('Available'), style: hmText(13, w: 700, color: c.success)),
          Text(tr('Tap to add a tenant'), style: T.xs(context, color: c.text2)),
        ]);
      case 'reserved':
        deco = BoxDecoration(color: c.warningSoft, borderRadius: BorderRadius.circular(22), border: Border.all(color: c.warningFill, width: 1.5));
        content = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          const HmTile(icon: 'clock', tone: Tone.amber, size: 36, iconSize: 17),
          const SizedBox(height: 8),
          Text(tr('Reserved'), style: hmText(13, w: 700, color: c.text)),
          if ((bed.notes ?? '').isNotEmpty) Text(bed.notes!, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.xs(context, color: c.text2)),
        ]);
      default:
        deco = BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: c.border));
        painter = Positioned.fill(child: ClipRRect(borderRadius: BorderRadius.circular(22), child: CustomPaint(painter: Hatch(c.card, c.sunken, 6))));
        content = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          const HmTile(icon: 'wrench', tone: Tone.slate, size: 36, iconSize: 16),
          const SizedBox(height: 8),
          Text(tr('Under maintenance'), style: hmText(13, w: 700, color: c.text)),
          if ((bed.notes ?? '').isNotEmpty) Text(bed.notes!, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.xs(context, color: c.text2)),
        ]);
    }
    final slot = Container(
      constraints: const BoxConstraints(minHeight: 118),
      decoration: deco,
      child: Stack(children: [
        if (painter != null) painter,
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(12, w: 700, ls: .06, color: s == 'available' ? c.success : c.text2))),
              HmIcon('bed', size: 16, color: c.text),
            ]),
            const SizedBox(height: 10),
            content,
          ]),
        ),
      ]),
    );
    final w = s == 'available'
        ? DashedBorder(color: c.successFill, radius: 22, width: 1.5, child: slot)
        : slot;
    return Pressable(
      scale: .97,
      onTap: () async {
        if (s == 'available') {
          await showFreeBedSheet(context, bed, onChanged: onChanged);
          return;
        }
        await hmPush(context, BedDetailScreen(bedId: bed.id));
        onChanged();
      },
      child: w,
    );
  }
}
