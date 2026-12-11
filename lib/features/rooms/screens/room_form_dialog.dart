import 'package:flutter/material.dart';

import '../../../data/models/room.dart';

const roomTypes = {'single': 'Single', 'double': 'Double', 'triple': 'Triple', 'dormitory': 'Dormitory'};

class RoomFormResult {
  const RoomFormResult({
    required this.roomNumber,
    required this.type,
    required this.monthlyRent,
    required this.securityDeposit,
    this.floor,
    this.description,
    this.isAc = false,
  });

  final String roomNumber;
  final String type;
  final double monthlyRent;
  final double securityDeposit;
  final int? floor;
  final String? description;
  final bool isAc;
}

Future<RoomFormResult?> showRoomFormDialog(BuildContext context, {Room? existing}) {
  final numberController = TextEditingController(text: existing?.roomNumber ?? '');
  final rentController = TextEditingController(text: existing?.monthlyRent.toStringAsFixed(0) ?? '');
  final depositController = TextEditingController(text: existing?.securityDeposit?.toStringAsFixed(0) ?? '');
  final floorController = TextEditingController(text: existing?.floor?.toString() ?? '');
  final descriptionController = TextEditingController(text: existing?.description ?? '');
  String type = existing?.type ?? 'single';
  bool isAc = existing?.isAc ?? false;

  return showDialog<RoomFormResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(existing == null ? 'Add Room' : 'Edit Room'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: numberController, decoration: const InputDecoration(labelText: 'Room number')),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: roomTypes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (v) => setState(() => type = v ?? type),
              ),
              const SizedBox(height: 8),
              TextField(controller: rentController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Monthly rent (₹)')),
              const SizedBox(height: 8),
              TextField(controller: depositController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Security deposit (₹)')),
              const SizedBox(height: 8),
              TextField(controller: floorController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Floor (optional)')),
              const SizedBox(height: 8),
              TextField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Description (optional)')),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('AC Room'),
                value: isAc,
                onChanged: (v) => setState(() => isAc = v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(
              ctx,
              RoomFormResult(
                roomNumber: numberController.text.trim(),
                type: type,
                monthlyRent: double.tryParse(rentController.text) ?? 0,
                securityDeposit: double.tryParse(depositController.text) ?? 0,
                floor: int.tryParse(floorController.text),
                description: descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
                isAc: isAc,
              ),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
