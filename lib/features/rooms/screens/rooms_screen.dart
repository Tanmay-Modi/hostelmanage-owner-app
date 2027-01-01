import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/room.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/bed_icon.dart';
import 'room_detail_screen.dart';
import 'room_form_dialog.dart';
import '../../../core/l10n/l10n.dart';

/// Add-room flow shared by the Rooms screen and the dashboard quick action.
///
/// Works through the app's [ProviderContainer] (read while [context] is
/// mounted) instead of a caller's `WidgetRef`: the "Create new" sheet that
/// starts this flow is closed, and its `ref` disposed, before the room is
/// saved.
Future<void> createRoomFlow(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  String? added;
  final saved = await showRoomFormDialog(context, onSubmit: (result) async {
    final propertyId = await container.read(myFirstPropertyIdProvider.future);
    if (propertyId == null) throw ApiException(message: tr('Add a hostel before adding rooms.'));
    if (result.floor != null) {
      final floors = await container.read(floorRepositoryProvider).list();
      final exists = floors.any((f) => f.floorNumber == result.floor);
      if (!exists) {
        final label = result.floor == 0 ? tr('Ground Floor') : tr('Floor {0}', [result.floor]);
        await container.read(floorRepositoryProvider).create(floorNumber: result.floor!, label: label);
      }
    }
    final room = await container.read(roomRepositoryProvider).create(
          propertyId: propertyId,
          roomNumber: result.roomNumber,
          type: result.type,
          monthlyRent: result.monthlyRent,
          securityDeposit: result.securityDeposit,
          floor: result.floor,
          description: result.description,
          isAc: result.isAc,
        );
    final bedCount = switch (result.type) { 'single' => 1, 'double' => 2, 'triple' => 3, _ => 4 };
    await container.read(bedRepositoryProvider).bulkCreate(
          roomId: room.id,
          bedCodePrefix: '${result.roomNumber}-',
          count: bedCount,
        );
    added = result.roomNumber;
    container.invalidate(roomsProvider);
    container.invalidate(bedsProvider);
    container.invalidate(floorsProvider);
  });
  if (saved && context.mounted) showToast(context, tr('Room {0} added with beds', [added]));
}

String floorLabel(int? f) => f == null ? tr('No floor set') : (f == 0 ? tr('Ground floor') : tr('Floor {0}', [f]));
String floorShort(int? f) => f == null ? tr('Other') : switch (f) { 0 => tr('Ground'), 1 => tr('1st'), 2 => tr('2nd'), 3 => tr('3rd'), _ => tr('{0}th', [f]) };

List<Bed> bedsOf(Room r, List<Bed> beds) => beds.where((b) => b.roomId == r.id || (b.roomId == null && b.roomNumber == r.roomNumber)).toList()..sort((a, b) => a.bedCode.compareTo(b.bedCode));

/// Prototype `SCREENS.rooms`.
class RoomsScreen extends ConsumerStatefulWidget {
  const RoomsScreen({super.key});

  @override
  ConsumerState<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends ConsumerState<RoomsScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshInventory);
  }

  void _refreshInventory() {
    ref.invalidate(roomsProvider);
    ref.invalidate(bedsProvider);
    ref.invalidate(availableBedsProvider);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  String _view = 'all';
  int? _floor; // null = all
  bool _allFloors = true;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final roomsA = ref.watch(roomsProvider);
    final beds = ref.watch(bedsProvider).valueOrNull ?? const <Bed>[];
    final all = [...?roomsA.valueOrNull]..sort((a, b) => a.roomNumber.compareTo(b.roomNumber));
    bool hasVac(Room r) => bedsOf(r, beds).any((b) => b.status == 'available');
    bool full(Room r) {
      final bs = bedsOf(r, beds);
      return bs.isNotEmpty && bs.every((b) => b.status == 'occupied');
    }

    bool mnt(Room r) => r.status == 'maintenance' || bedsOf(r, beds).any((b) => b.status == 'maintenance');
    var rooms = all;
    if (!_allFloors) rooms = rooms.where((r) => r.floor == _floor).toList();
    rooms = switch (_view) { 'vacant' => rooms.where(hasVac).toList(), 'full' => rooms.where(full).toList(), 'mnt' => rooms.where(mnt).toList(), _ => rooms };
    final floors = <int?>{for (final r in all) r.floor}.toList()..sort((a, b) => (a ?? 999).compareTo(b ?? 999));
    final shownFloors = <int?>{for (final r in rooms) r.floor}.toList()..sort((a, b) => (a ?? 999).compareTo(b ?? 999));
    final vac = beds.where((b) => b.status == 'available').length;

    final List<Widget> body;
    if (!roomsA.hasValue && roomsA.isLoading) {
      body = [const SkeletonList(rows: 4)];
    } else if (roomsA.hasError && !roomsA.hasValue) {
      body = [ErrorCard(what: 'rooms', onRetry: () => ref.invalidate(roomsProvider))];
    } else if (all.isEmpty) {
      body = [
        const SizedBox(height: 8),
        EmptyCard(
          kind: 'room',
          title: tr('No rooms yet'),
          message: tr('Add rooms and beds to start assigning tenants.'),
          action: HmButton(label: tr('Add a room'), icon: 'plus', size: BtnSize.md, onTap: () => createRoomFlow(context)),
        ),
      ];
    } else {
      final totalBeds = beds.length;
      final occBeds = beds.where((b) => b.status == 'occupied').length;
      final mntBeds = beds.where((b) => b.status == 'maintenance').length;
      body = [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(20), boxShadow: c.sh1),
          child: Row(children: [
            _Stat(label: tr('Rooms'), value: '${all.length}', color: c.text),
            _StatDivider(color: c.border),
            _Stat(label: tr('Beds'), value: '$totalBeds', color: c.text),
            _StatDivider(color: c.border),
            _Stat(label: tr('Occupied'), value: '$occBeds', color: c.success),
            _StatDivider(color: c.border),
            _Stat(label: tr('Available'), value: '$vac', color: c.primary),
            if (mntBeds > 0) ...[
              _StatDivider(color: c.border),
              _Stat(label: tr('Maint.'), value: '$mntBeds', color: c.warning),
            ],
          ]),
        ),
        const SizedBox(height: 14),
        HmChips<String>(
          value: _view,
          onChanged: (v) => setState(() => _view = v),
          options: [('all', tr('All rooms'), null), ('vacant', tr('Has vacancy'), all.where(hasVac).length), ('full', tr('Full'), null), ('mnt', tr('Maintenance'), null)],
        ),
        if (floors.length > 1) ...[
          const SizedBox(height: 12),
          HmSegmented<String>(
            options: [('all', tr('All')), for (final f in floors) ('$f', floorShort(f))],
            value: _allFloors ? 'all' : '$_floor',
            onChanged: (v) => setState(() {
              _allFloors = v == 'all';
              _floor = v == 'all' || v == 'null' ? null : int.tryParse(v);
            }),
          ),
        ],
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 12),
          child: Wrap(spacing: 14, runSpacing: 6, children: [
            for (final s in [('occupied', tr('Occupied')), ('available', tr('Available')), ('maintenance', tr('Maintenance'))])
              Row(mainAxisSize: MainAxisSize.min, children: [BedDot(status: s.$1), const SizedBox(width: 6), Text(s.$2, style: hmText(12.5, color: c.text2))]),
          ]),
        ),
        if (rooms.isEmpty)
          Padding(padding: EdgeInsets.only(top: 16), child: EmptyCard(kind: 'room', title: tr('No rooms match'), message: tr('Try a different floor or filter.')))
        else
          for (final f in shownFloors) ...[
            Builder(builder: (context) {
              final fr = rooms.where((r) => r.floor == f).toList();
              final fb = fr.expand((r) => bedsOf(r, beds)).toList();
              return Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
                child: Row(children: [
                  Expanded(child: Text(f == null && floors.length == 1 ? tr('All rooms') : floorLabel(f), style: hmText(15, w: 700, color: c.text))),
                  Text(tr('{0} free · {1}/{2} occupied', [fb.where((b) => b.status == 'available').length, fb.where((b) => b.status == 'occupied').length, fb.length]), style: T.small(context, color: c.text2)),
                ]),
              );
            }),
            Grid(columns: 2, children: [for (final r in rooms.where((r) => r.floor == f)) _RoomCard(room: r, beds: bedsOf(r, beds))]),
          ],
      ];
    }

    return HmScreen(
      title: tr('Rooms & beds'),
      subtitle: roomsA.hasValue ? Text(tr('{0} · {1} · {2} available', [plural(all.length, 'room'), plural(beds.length, 'bed'), vac])) : null,
      right: [HmIconButton(icon: 'plus', iconSize: 24, sw: 2, semanticLabel: tr('Add room'), onTap: () => createRoomFlow(context))],
      onRefresh: () async {
        ref.invalidate(bedsProvider);
        ref.invalidate(roomsProvider);
        await ref.read(roomsProvider.future);
      },
      children: body,
    );
  }
}

class _RoomCard extends ConsumerWidget {
  const _RoomCard({required this.room, required this.beds});
  final Room room;
  final List<Bed> beds;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final occ = beds.where((b) => b.status == 'occupied').length;
    final cap = beds.isNotEmpty ? beds.length : room.capacity;
    return Semantics(
      button: true,
      label: tr('Room {0}, {1} of {2} occupied', [room.roomNumber, occ, cap]),
      child: Pressable(
        onTap: () async {
          final providers = context.providers;
          await hmPush(context, RoomDetailScreen(roomId: room.id));
          providers.invalidate(roomsProvider);
          providers.invalidate(bedsProvider);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(24), boxShadow: c.sh1),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(room.roomNumber, maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(19, w: 750, ls: -.02, color: c.text))),
              if (room.isAc) HmBadge(tr('AC'), tone: Tone.blue, icon: 'snow', height: 20),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 5, runSpacing: 5, children: [
              if (beds.isEmpty)
                for (var i = 0; i < room.capacity; i++) BedDot(status: room.status == 'maintenance' ? 'maintenance' : 'available')
              else
                for (final b in beds) BedDot(status: b.status),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Text('${tr('{0}/{1} occupied', [occ, cap])} · ${tr(room.typeLabel)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(12, w: 600, color: c.text2))),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              if (cap - occ > 0)
                Text(tr('{0} bed{1} free', [cap - occ, cap - occ > 1 ? 's' : '']), style: hmText(12, w: 700, color: c.primary))
              else
                Text(tr('Full'), style: hmText(12, w: 700, color: c.success)),
              const Spacer(),
              Text(inrS(room.monthlyRent), style: hmText(12, w: 700, color: c.text, tabular: true)),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Text(value, style: hmText(22, w: 800, color: color, tabular: true)),
        const SizedBox(height: 2),
        Text(label, style: T.xs(context, color: context.c.text2)),
      ]),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: color);
  }
}
