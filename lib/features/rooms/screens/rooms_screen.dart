import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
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
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(roomsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Rooms')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _create(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(roomsProvider.future),
        child: AsyncListView<Room>(
          asyncValue: roomsAsync,
          emptyIcon: Icons.meeting_room_outlined,
          emptyMessage: 'No rooms yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, room) => AppListCard(
            leading: const AppListIcon(icon: Icons.meeting_room_outlined),
            title: 'Room ${room.roomNumber}',
            subtitle: '${room.typeLabel} · Capacity ${room.capacity} · ₹${room.monthlyRent.toStringAsFixed(0)}/mo',
            trailing: StatusChip(label: room.status, color: statusColor(room.status)),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => RoomDetailScreen(roomId: room.id)))
                .then((_) => ref.invalidate(roomsProvider)),
          ),
        ),
      ),
    );
  }
}
