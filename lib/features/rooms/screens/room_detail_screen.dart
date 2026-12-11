import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/status_chip.dart';
import 'room_form_dialog.dart';

final _roomDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(roomRepositoryProvider).get(id);
});

class RoomDetailScreen extends ConsumerStatefulWidget {
  const RoomDetailScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends ConsumerState<RoomDetailScreen> {
  void _refresh() => ref.invalidate(_roomDetailProvider(widget.roomId));

  Future<void> _edit() async {
    final room = await ref.read(_roomDetailProvider(widget.roomId).future);
    if (!mounted) return;

    final result = await showRoomFormDialog(context, existing: room);
    if (result == null) return;

    try {
      await ref.read(roomRepositoryProvider).update(
            id: widget.roomId,
            propertyId: room.propertyId!,
            roomNumber: result.roomNumber,
            type: result.type,
            monthlyRent: result.monthlyRent,
            securityDeposit: result.securityDeposit,
            floor: result.floor,
            description: result.description,
            isAc: result.isAc,
          );
      ref.invalidate(roomsProvider);
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  Future<void> _setMaintenance() async {
    try {
      await ref.read(roomRepositoryProvider).setMaintenance(widget.roomId);
      ref.invalidate(roomsProvider);
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete room?'),
        content: const Text('This also removes its beds. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(roomRepositoryProvider).delete(widget.roomId);
      ref.invalidate(roomsProvider);
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomAsync = ref.watch(_roomDetailProvider(widget.roomId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Room Detail'),
        actions: [
          IconButton(icon: const Icon(Icons.edit_outlined), onPressed: _edit),
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: roomAsync.when(
        data: (room) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Room ${room.roomNumber}', style: Theme.of(context).textTheme.titleLarge),
                StatusChip(label: room.status, color: statusColor(room.status)),
              ],
            ),
            const SizedBox(height: 8),
            Text('${room.typeLabel} · Capacity ${room.capacity}${room.isAc ? ' · AC' : ''}'),
            const SizedBox(height: 4),
            Text('₹${room.monthlyRent.toStringAsFixed(0)}/mo · Deposit ₹${room.securityDeposit?.toStringAsFixed(0) ?? '0'}'),
            if (room.floor != null) ...[
              const SizedBox(height: 4),
              Text('Floor ${room.floor}'),
            ],
            if (room.description != null && room.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(room.description!),
            ],
            const SizedBox(height: 24),
            if (room.status != 'maintenance')
              OutlinedButton(onPressed: _setMaintenance, child: const Text('Mark as Under Maintenance')),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Could not load room: $error')),
      ),
    );
  }
}
