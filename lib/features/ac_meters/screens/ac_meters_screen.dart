import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/ac_meter.dart';
import '../../../data/models/room.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';

class AcMetersScreen extends ConsumerWidget {
  const AcMetersScreen({super.key});

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final rooms = await ref.read(roomsProvider.future);
    if (!context.mounted) return;

    final codeController = TextEditingController();
    final prevController = TextEditingController(text: '0');
    final currController = TextEditingController();
    final rateController = TextEditingController(text: '8');
    final dateController = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
    Room? selectedRoom;

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Meter Reading'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: codeController, decoration: const InputDecoration(labelText: 'Meter code')),
                const SizedBox(height: 8),
                DropdownButtonFormField<Room>(
                  initialValue: selectedRoom,
                  decoration: const InputDecoration(labelText: 'Room (must be an AC room)'),
                  items: rooms.map((r) => DropdownMenuItem(value: r, child: Text('Room ${r.roomNumber}'))).toList(),
                  onChanged: (v) => setState(() => selectedRoom = v),
                ),
                const SizedBox(height: 8),
                TextField(controller: prevController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Previous reading')),
                const SizedBox(height: 8),
                TextField(controller: currController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Current reading')),
                const SizedBox(height: 8),
                TextField(controller: rateController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Rate per unit (₹)')),
                const SizedBox(height: 8),
                TextField(controller: dateController, decoration: const InputDecoration(labelText: 'Reading date')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                if (selectedRoom == null) return;
                try {
                  await ref.read(acMeterRepositoryProvider).create(
                        meterCode: codeController.text.trim(),
                        roomId: selectedRoom!.id,
                        previousReading: double.tryParse(prevController.text) ?? 0,
                        currentReading: double.tryParse(currController.text) ?? 0,
                        ratePerUnit: double.tryParse(rateController.text) ?? 0,
                        readingDate: dateController.text.trim(),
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

    if (created == true) ref.invalidate(acMetersProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metersAsync = ref.watch(acMetersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AC Meters')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(acMetersProvider.future),
        child: AsyncListView<AcMeter>(
          asyncValue: metersAsync,
          emptyIcon: Icons.ac_unit_outlined,
          emptyMessage: 'No AC meter readings yet. Tap + to add one.',
          itemBuilder: (context, meter) => ListTile(
            title: Text('${meter.meterCode} — Room ${meter.roomNumber}'),
            subtitle: Text('${meter.unitsConsumed.toStringAsFixed(1)} units · ${meter.readingDate}'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${meter.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                StatusChip(label: meter.status, color: statusColor(meter.status)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
