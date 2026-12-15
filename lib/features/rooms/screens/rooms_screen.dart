import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/bed_occupancy_grid.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/icon_tile.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/room.dart';
import 'room_detail_screen.dart';
import 'room_form_dialog.dart';

class RoomsScreen extends ConsumerWidget {
  const RoomsScreen({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final result = await showRoomFormDialog(context);
    if (result == null) return;

    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null) return;
      await ref.read(roomRepositoryProvider).create(
            propertyId: propertyId,
            roomNumber: result.roomNumber,
            type: result.type,
            monthlyRent: result.monthlyRent,
            securityDeposit: result.securityDeposit,
            floor: result.floor,
            description: result.description,
            isAc: result.isAc,
          );
      ref.invalidate(roomsProvider);
    } on ApiException catch (e) {
      if (context.mounted) AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(roomsProvider);
    final bedsAsync = ref.watch(bedsProvider);
    final beds = bedsAsync.maybeWhen(data: (list) => list, orElse: () => const <Bed>[]);

    return Scaffold(
      appBar: AppBar(title: const Text('Rooms')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _create(context, ref),
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(roomsProvider.future),
        child: AsyncListView<Room>(
          asyncValue: roomsAsync,
          emptyIcon: LucideIcons.door_closed,
          emptyMessage: 'No rooms yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, room) {
            final roomBeds = beds.where((b) => b.roomId == room.id).toList();
            return AppListCard(
              leading: const IconTile(icon: LucideIcons.door_closed, tileColor: TileColor.blue),
              title: 'Room ${room.roomNumber}',
              subtitle: '${room.typeLabel} · Capacity ${room.capacity} · ₹${room.monthlyRent.toStringAsFixed(0)}/mo',
              trailing: roomBeds.isEmpty
                  ? StatusChip(label: room.status, color: statusColor(context, room.status))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StatusChip(label: room.status, color: statusColor(context, room.status)),
                        const SizedBox(height: AppSpacing.xs),
                        BedOccupancyGrid(beds: roomBeds),
                      ],
                    ),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => RoomDetailScreen(roomId: room.id)))
                  .then((_) => ref.invalidate(roomsProvider)),
            );
          },
        ),
      ),
    );
  }
}
