import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/ac_meter.dart';
import '../../../data/models/room.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/utils/iterable_extensions.dart';
import '../../../shared/utils/error_message.dart';
import '../../../core/l10n/l10n.dart';

Map<String, String> get acMeterStatuses => {'pending': tr('Pending'), 'billed': tr('Billed'), 'paid': tr('Paid')};

class AcMeterFormScreen extends ConsumerStatefulWidget {
  const AcMeterFormScreen({super.key, this.existing});

  final AcMeter? existing;

  @override
  ConsumerState<AcMeterFormScreen> createState() => _AcMeterFormScreenState();
}

class _AcMeterFormScreenState extends ConsumerState<AcMeterFormScreen> {
  late final _codeController = TextEditingController(text: widget.existing?.meterCode ?? '');
  late final _prevController = TextEditingController(text: widget.existing?.previousReading.toString() ?? '0');
  late final _currController = TextEditingController(text: widget.existing?.currentReading.toString() ?? '');
  late final _rateController = TextEditingController(text: widget.existing?.ratePerUnit.toString() ?? '8');
  late final _dateController =
      TextEditingController(text: widget.existing?.readingDate ?? DateTime.now().toIso8601String().split('T').first);
  late String _status = widget.existing?.status ?? 'pending';
  Room? _selectedRoom;
  bool _saving = false;

  /// The server's reason, which says what to do: save an unusual reading on the
  /// website, or first take a reading off its bill.
  String? _error;

  Future<void> _save() async {
    if (_selectedRoom == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (widget.existing == null) {
        await ref.read(acMeterRepositoryProvider).create(
              meterCode: _codeController.text.trim(),
              roomId: _selectedRoom!.id,
              previousReading: double.tryParse(_prevController.text) ?? 0,
              currentReading: double.tryParse(_currController.text) ?? 0,
              ratePerUnit: double.tryParse(_rateController.text) ?? 0,
              readingDate: _dateController.text.trim(),
            );
      } else {
        await ref.read(acMeterRepositoryProvider).update(
              id: widget.existing!.id,
              meterCode: _codeController.text.trim(),
              roomId: _selectedRoom!.id,
              previousReading: double.tryParse(_prevController.text) ?? 0,
              currentReading: double.tryParse(_currController.text) ?? 0,
              ratePerUnit: double.tryParse(_rateController.text) ?? 0,
              readingDate: _dateController.text.trim(),
              status: _status,
            );
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.displayMessage);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomsAsync = ref.watch(roomsProvider);

    return roomsAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(body: Center(child: Text(friendlyErrorMessage(err, tr('Could not load rooms.'))))),
      data: (rooms) {
        _selectedRoom ??= rooms.where((r) => r.id == widget.existing?.roomId).firstOrNullSafe() ?? (rooms.isNotEmpty ? rooms.first : null);

        return AppFormScaffold(
          title: widget.existing == null ? tr('Add Meter Reading') : tr('Edit Meter Reading'),
          isSaving: _saving,
          onSave: _save,
          error: _error,
          children: [
            TextField(controller: _codeController, decoration: InputDecoration(labelText: tr('Meter code'))),
            formFieldGap,
            DropdownButtonFormField<Room>(
              initialValue: _selectedRoom,
              decoration: InputDecoration(labelText: tr('Room (must be an AC room)')),
              items: rooms.map((r) => DropdownMenuItem(value: r, child: Text(tr('Room {0}', [r.roomNumber])))).toList(),
              onChanged: (v) => setState(() => _selectedRoom = v),
            ),
            formFieldGap,
            TextField(controller: _prevController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: tr('Previous reading'))),
            formFieldGap,
            TextField(controller: _currController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: tr('Current reading'))),
            formFieldGap,
            TextField(controller: _rateController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: tr('Rate per unit (₹)'))),
            formFieldGap,
            TextField(controller: _dateController, decoration: InputDecoration(labelText: tr('Reading date'))),
            if (widget.existing != null) ...[
              formFieldGap,
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: InputDecoration(labelText: tr('Status')),
                items: acMeterStatuses.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (v) => setState(() => _status = v ?? _status),
              ),
            ],
          ],
        );
      },
    );
  }
}
