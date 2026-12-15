import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/staff.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_toast.dart';

const attendanceStatuses = {'present': 'Present', 'absent': 'Absent', 'late': 'Late', 'half_day': 'Half Day'};

class AttendanceFormScreen extends ConsumerStatefulWidget {
  const AttendanceFormScreen({super.key});

  @override
  ConsumerState<AttendanceFormScreen> createState() => _AttendanceFormScreenState();
}

class _AttendanceFormScreenState extends ConsumerState<AttendanceFormScreen> {
  final _dateController = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  String _status = 'present';
  Staff? _selectedStaff;
  bool _saving = false;

  Future<void> _save() async {
    if (_selectedStaff == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(attendanceRepositoryProvider).mark(
            staffId: _selectedStaff!.id,
            date: _dateController.text.trim(),
            status: _status,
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
    final staffAsync = ref.watch(staffProvider);

    return staffAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(body: Center(child: Text(friendlyErrorMessage(err, 'Could not load staff.')))),
      data: (staffList) {
        _selectedStaff ??= staffList.isNotEmpty ? staffList.first : null;

        return AppFormScaffold(
          title: 'Mark Attendance',
          isSaving: _saving,
          onSave: _save,
          children: [
            DropdownButtonFormField<Staff>(
              initialValue: _selectedStaff,
              decoration: const InputDecoration(labelText: 'Staff'),
              items: staffList.map((s) => DropdownMenuItem(value: s, child: Text(s.fullName))).toList(),
              onChanged: (v) => setState(() => _selectedStaff = v),
            ),
            formFieldGap,
            TextField(controller: _dateController, decoration: const InputDecoration(labelText: 'Date')),
            formFieldGap,
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: attendanceStatuses.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) => setState(() => _status = v ?? _status),
            ),
          ],
        );
      },
    );
  }
}
