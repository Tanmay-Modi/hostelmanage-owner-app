import 'package:flutter/material.dart';

import '../../../data/models/room.dart';
import '../../../shared/widgets/app_form_scaffold.dart';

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

/// Pushes a full-screen Add/Edit Room form, replacing the old popup dialog.
/// Returns the entered values on Save (same contract as before), or `null`
/// if the user backed out.
Future<RoomFormResult?> showRoomFormDialog(BuildContext context, {Room? existing}) {
  return Navigator.of(context).push<RoomFormResult>(
    MaterialPageRoute(builder: (_) => _RoomFormScreen(existing: existing)),
  );
}

class _RoomFormScreen extends StatefulWidget {
  const _RoomFormScreen({this.existing});

  final Room? existing;

  @override
  State<_RoomFormScreen> createState() => _RoomFormScreenState();
}

class _RoomFormScreenState extends State<_RoomFormScreen> {
  late final _numberController = TextEditingController(text: widget.existing?.roomNumber ?? '');
  late final _rentController = TextEditingController(text: widget.existing?.monthlyRent.toStringAsFixed(0) ?? '');
  late final _depositController = TextEditingController(text: widget.existing?.securityDeposit?.toStringAsFixed(0) ?? '');
  late final _floorController = TextEditingController(text: widget.existing?.floor?.toString() ?? '');
  late final _descriptionController = TextEditingController(text: widget.existing?.description ?? '');
  late String _type = widget.existing?.type ?? 'single';
  late bool _isAc = widget.existing?.isAc ?? false;

  void _save() {
    Navigator.pop(
      context,
      RoomFormResult(
        roomNumber: _numberController.text.trim(),
        type: _type,
        monthlyRent: double.tryParse(_rentController.text) ?? 0,
        securityDeposit: double.tryParse(_depositController.text) ?? 0,
        floor: int.tryParse(_floorController.text),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        isAc: _isAc,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppFormScaffold(
      title: widget.existing == null ? 'Add Room' : 'Edit Room',
      onSave: () async => _save(),
      children: [
        TextField(controller: _numberController, decoration: const InputDecoration(labelText: 'Room number')),
        formFieldGap,
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: const InputDecoration(labelText: 'Type'),
          items: roomTypes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => _type = v ?? _type),
        ),
        formFieldGap,
        TextField(controller: _rentController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Monthly rent (₹)')),
        formFieldGap,
        TextField(controller: _depositController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Security deposit (₹)')),
        formFieldGap,
        TextField(controller: _floorController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Floor (optional)')),
        formFieldGap,
        TextField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Description (optional)')),
        formFieldGap,
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('AC Room'),
          value: _isAc,
          onChanged: (v) => setState(() => _isAc = v),
        ),
      ],
    );
  }
}
