import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/room.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/utils/iterable_extensions.dart';
import '../../../shared/utils/error_message.dart';
import '../../../core/l10n/l10n.dart';

Map<String, String> get bedStatuses => {'available': tr('Available'), 'reserved': tr('Reserved'), 'maintenance': tr('Maintenance')};

class BedEditFormScreen extends ConsumerStatefulWidget {
  const BedEditFormScreen({super.key, required this.bed});

  final Bed bed;

  @override
  ConsumerState<BedEditFormScreen> createState() => _BedEditFormScreenState();
}

class _BedEditFormScreenState extends ConsumerState<BedEditFormScreen> {
  late final _codeController = TextEditingController(text: widget.bed.bedCode);
  late final _notesController = TextEditingController(text: widget.bed.notes ?? '');
  late String _status = widget.bed.status != null && bedStatuses.containsKey(widget.bed.status) ? widget.bed.status! : 'available';
  Room? _selectedRoom;
  bool _saving = false;

  Future<void> _save() async {
    if (_selectedRoom == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(bedRepositoryProvider).update(
            id: widget.bed.id,
            roomId: _selectedRoom!.id,
            bedCode: _codeController.text.trim(),
            status: widget.bed.status == 'occupied' ? 'occupied' : _status,
            notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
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
        _selectedRoom ??= rooms.where((r) => r.id == widget.bed.roomId).firstOrNullSafe() ?? (rooms.isNotEmpty ? rooms.first : null);

        return AppFormScaffold(
          title: tr('Edit Bed'),
          isSaving: _saving,
          onSave: _save,
          children: [
            DropdownButtonFormField<Room>(
              initialValue: _selectedRoom,
              decoration: InputDecoration(labelText: tr('Room')),
              items: rooms.map((r) => DropdownMenuItem(value: r, child: Text(tr('Room {0}', [r.roomNumber])))).toList(),
              onChanged: (v) => setState(() => _selectedRoom = v),
            ),
            formFieldGap,
            TextField(controller: _codeController, decoration: InputDecoration(labelText: tr('Bed code'))),
            formFieldGap,
            if (widget.bed.status != 'occupied')
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: InputDecoration(labelText: tr('Status')),
                items: bedStatuses.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (v) => setState(() => _status = v ?? _status),
              ),
            formFieldGap,
            TextField(controller: _notesController, decoration: InputDecoration(labelText: tr('Notes (optional)'))),
          ],
        );
      },
    );
  }
}
