import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/ac_meter.dart';
import '../../../data/models/room.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';

const _acMeterStatuses = {'pending': 'Pending', 'billed': 'Billed', 'paid': 'Paid'};

class AcMetersScreen extends ConsumerWidget {
  const AcMetersScreen({super.key});

  Future<void> _showFormDialog(BuildContext context, WidgetRef ref, {AcMeter? existing}) async {
    final rooms = await ref.read(roomsProvider.future);
    if (!context.mounted) return;

    final codeController = TextEditingController(text: existing?.meterCode ?? '');
    final prevController = TextEditingController(text: existing?.previousReading.toString() ?? '0');
    final currController = TextEditingController(text: existing?.currentReading.toString() ?? '');
    final rateController = TextEditingController(text: existing?.ratePerUnit.toString() ?? '8');
    final dateController = TextEditingController(text: existing?.readingDate ?? DateTime.now().toIso8601String().split('T').first);
    String status = existing?.status ?? 'pending';

    final matching = rooms.where((r) => r.id == existing?.roomId);
    Room? selectedRoom = matching.isNotEmpty ? matching.first : (rooms.isNotEmpty ? rooms.first : null);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Add Meter Reading' : 'Edit Meter Reading'),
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
                if (existing != null) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: _acMeterStatuses.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                    onChanged: (v) => setState(() => status = v ?? status),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                if (selectedRoom == null) return;
                try {
                  if (existing == null) {
                    await ref.read(acMeterRepositoryProvider).create(
                          meterCode: codeController.text.trim(),
                          roomId: selectedRoom!.id,
                          previousReading: double.tryParse(prevController.text) ?? 0,
                          currentReading: double.tryParse(currController.text) ?? 0,
                          ratePerUnit: double.tryParse(rateController.text) ?? 0,
                          readingDate: dateController.text.trim(),
                        );
                  } else {
                    await ref.read(acMeterRepositoryProvider).update(
                          id: existing.id,
                          meterCode: codeController.text.trim(),
                          roomId: selectedRoom!.id,
                          previousReading: double.tryParse(prevController.text) ?? 0,
                          currentReading: double.tryParse(currController.text) ?? 0,
                          ratePerUnit: double.tryParse(rateController.text) ?? 0,
                          readingDate: dateController.text.trim(),
                          status: status,
                        );
                  }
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

    if (saved == true) ref.invalidate(acMetersProvider);
  }

  Future<void> _delete(WidgetRef ref, AcMeter meter) async {
    await ref.read(acMeterRepositoryProvider).delete(meter.id);
    ref.invalidate(acMetersProvider);
  }

  Future<void> _pay(WidgetRef ref, AcMeter meter) async {
    await ref.read(acMeterRepositoryProvider).pay(meter.id);
    ref.invalidate(acMetersProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metersAsync = ref.watch(acMetersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AC Meters')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(context, ref),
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
            onTap: () => _showFormDialog(context, ref, existing: meter),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹${meter.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    StatusChip(label: meter.status, color: statusColor(meter.status)),
                  ],
                ),
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'pay') _pay(ref, meter);
                    if (action == 'delete') _delete(ref, meter);
                  },
                  itemBuilder: (context) => [
                    if (meter.status != 'paid') const PopupMenuItem(value: 'pay', child: Text('Mark as Paid')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
