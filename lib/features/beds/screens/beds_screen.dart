import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/room.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'bed_detail_screen.dart';

class BedsScreen extends ConsumerWidget {
  const BedsScreen({super.key});

  Future<void> _showAddMenu(BuildContext context, WidgetRef ref) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.bed_outlined),
              title: const Text('Add a single bed'),
              onTap: () => Navigator.pop(ctx, 'single'),
            ),
            ListTile(
              leading: const Icon(Icons.library_add_outlined),
              title: const Text('Add multiple beds (bulk)'),
              onTap: () => Navigator.pop(ctx, 'bulk'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted) return;
    if (action == 'single') {
      await _showCreateDialog(context, ref);
    } else if (action == 'bulk') {
      await _showBulkCreateDialog(context, ref);
    }
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final rooms = await ref.read(roomsProvider.future);
    if (!context.mounted) return;

    Room? selectedRoom = rooms.isNotEmpty ? rooms.first : null;
    final codeController = TextEditingController();
    final notesController = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Bed'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<Room>(
                  initialValue: selectedRoom,
                  decoration: const InputDecoration(labelText: 'Room'),
                  items: rooms.map((r) => DropdownMenuItem(value: r, child: Text('Room ${r.roomNumber}'))).toList(),
                  onChanged: (v) => setState(() => selectedRoom = v),
                ),
                const SizedBox(height: 8),
                TextField(controller: codeController, decoration: const InputDecoration(labelText: 'Bed code (e.g. A1)')),
                const SizedBox(height: 8),
                TextField(controller: notesController, decoration: const InputDecoration(labelText: 'Notes (optional)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                if (selectedRoom == null) return;
                try {
                  await ref.read(bedRepositoryProvider).create(
                        roomId: selectedRoom!.id,
                        bedCode: codeController.text.trim(),
                        notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                      );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on ApiException catch (e) {
                  if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.displayMessage)));
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (created == true) ref.invalidate(bedsProvider);
  }

  Future<void> _showBulkCreateDialog(BuildContext context, WidgetRef ref) async {
    final rooms = await ref.read(roomsProvider.future);
    if (!context.mounted) return;

    Room? selectedRoom = rooms.isNotEmpty ? rooms.first : null;
    final prefixController = TextEditingController();
    final countController = TextEditingController(text: '2');

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Bulk Add Beds'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<Room>(
                  initialValue: selectedRoom,
                  decoration: const InputDecoration(labelText: 'Room'),
                  items: rooms.map((r) => DropdownMenuItem(value: r, child: Text('Room ${r.roomNumber}'))).toList(),
                  onChanged: (v) => setState(() => selectedRoom = v),
                ),
                const SizedBox(height: 8),
                TextField(controller: prefixController, decoration: const InputDecoration(labelText: 'Bed code prefix (e.g. Room1-)')),
                const SizedBox(height: 8),
                TextField(controller: countController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'How many beds?')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                if (selectedRoom == null) return;
                try {
                  await ref.read(bedRepositoryProvider).bulkCreate(
                        roomId: selectedRoom!.id,
                        bedCodePrefix: prefixController.text.trim(),
                        count: int.tryParse(countController.text) ?? 1,
                      );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on ApiException catch (e) {
                  if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.displayMessage)));
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (created == true) ref.invalidate(bedsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bedsAsync = ref.watch(bedsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Beds')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMenu(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(bedsProvider.future),
        child: AsyncListView<Bed>(
          asyncValue: bedsAsync,
          emptyIcon: Icons.bed_outlined,
          emptyMessage: 'No beds found for your property. Tap + to add one.',
          itemBuilder: (context, bed) => ListTile(
            title: Text('Room ${bed.roomNumber} — Bed ${bed.bedCode}'),
            subtitle: Text('₹${bed.monthlyRent.toStringAsFixed(0)}/mo'),
            trailing: StatusChip(label: bed.status ?? '', color: statusColor(bed.status ?? '')),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => BedDetailScreen(bedId: bed.id)))
                .then((_) => ref.invalidate(bedsProvider)),
          ),
        ),
      ),
    );
  }
}
