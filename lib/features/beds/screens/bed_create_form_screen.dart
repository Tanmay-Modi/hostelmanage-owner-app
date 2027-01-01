import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/room.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/utils/error_message.dart';
import '../../../core/l10n/l10n.dart';

class BedCreateFormScreen extends ConsumerStatefulWidget {
  const BedCreateFormScreen({super.key});

  @override
  ConsumerState<BedCreateFormScreen> createState() => _BedCreateFormScreenState();
}

class _BedCreateFormScreenState extends ConsumerState<BedCreateFormScreen> {
  final _codeController = TextEditingController();
  final _notesController = TextEditingController();
  Room? _selectedRoom;
  bool _saving = false;

  Future<void> _save() async {
    if (_selectedRoom == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(bedRepositoryProvider).create(
            roomId: _selectedRoom!.id,
            bedCode: _codeController.text.trim(),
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
        _selectedRoom ??= rooms.isNotEmpty ? rooms.first : null;

        return AppFormScaffold(
          title: tr('Add Bed'),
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
            TextField(controller: _codeController, decoration: InputDecoration(labelText: tr('Bed code (e.g. A1)'))),
            formFieldGap,
            TextField(controller: _notesController, decoration: InputDecoration(labelText: tr('Notes (optional)'))),
          ],
        );
      },
    );
  }
}
