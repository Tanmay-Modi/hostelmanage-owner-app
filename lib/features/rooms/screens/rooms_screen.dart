import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/status_chip.dart';

class RoomsScreen extends ConsumerWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(roomsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Rooms')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(roomsProvider.future),
        child: roomsAsync.when(
          data: (rooms) {
            if (rooms.isEmpty) {
              return ListView(
                children: const [
                  Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No rooms yet.'))),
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
