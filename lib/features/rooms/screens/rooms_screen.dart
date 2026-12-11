import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/status_chip.dart';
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
        child: roomsAsync.when(
          data: (rooms) {
            if (rooms.isEmpty) {
              return ListView(
                children: const [
                  Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No rooms yet. Tap + to add one.'))),
                ],
              );
            }
            return ListView.separated(
              itemCount: rooms.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final room = rooms[index];
                return ListTile(
                  title: Text('Room ${room.roomNumber}'),
                  subtitle: Text('${room.typeLabel} · Capacity ${room.capacity} · ₹${room.monthlyRent.toStringAsFixed(0)}/mo'),
                  trailing: StatusChip(label: room.status, color: statusColor(room.status)),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => RoomDetailScreen(roomId: room.id)))
                      .then((_) => ref.invalidate(roomsProvider)),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Could not load rooms: $error')),
        ),
      ),
    );
  }
}
