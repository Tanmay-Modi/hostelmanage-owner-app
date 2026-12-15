import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/room.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_toast.dart';

class BedBulkCreateFormScreen extends ConsumerStatefulWidget {
  const BedBulkCreateFormScreen({super.key});

  @override
  ConsumerState<BedBulkCreateFormScreen> createState() => _BedBulkCreateFormScreenState();
}

class _BedBulkCreateFormScreenState extends ConsumerState<BedBulkCreateFormScreen> {
  final _prefixController = TextEditingController();
  final _countController = TextEditingController(text: '2');
  Room? _selectedRoom;
  bool _saving = false;

  Future<void> _save() async {
    if (_selectedRoom == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(bedRepositoryProvider).bulkCreate(
            roomId: _selectedRoom!.id,
            bedCodePrefix: _prefixController.text.trim(),
            count: int.tryParse(_countController.text) ?? 1,
          );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomsAsync = ref.watch(roomsProvider);

    return roomsAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(body: Center(child: Text(friendlyErrorMessage(err, 'Could not load rooms.')))),
      data: (rooms) {
        _selectedRoom ??= rooms.isNotEmpty ? rooms.first : null;

        return AppFormScaffold(
          title: 'Bulk Add Beds',
          isSaving: _saving,
          onSave: _save,
          children: [
            DropdownButtonFormField<Room>(
              initialValue: _selectedRoom,
              decoration: const InputDecoration(labelText: 'Room'),
              items: rooms.map((r) => DropdownMenuItem(value: r, child: Text('Room ${r.roomNumber}'))).toList(),
              onChanged: (v) => setState(() => _selectedRoom = v),
            ),
            formFieldGap,
            TextField(controller: _prefixController, decoration: const InputDecoration(labelText: 'Bed code prefix (e.g. Room1-)')),
            formFieldGap,
            TextField(controller: _countController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'How many beds?')),
          ],
        );
      },
    );
  }
}
