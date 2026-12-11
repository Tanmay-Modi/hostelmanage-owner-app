import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/attendance_summary.dart';
import '../../../data/models/staff.dart';
import '../../../shared/widgets/empty_state.dart';

const _statuses = {'present': 'Present', 'absent': 'Absent', 'late': 'Late', 'half_day': 'Half Day'};

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  Future<void> _showMarkDialog(BuildContext context, WidgetRef ref) async {
    final staffAsync = await ref.read(staffProvider.future);
    if (!context.mounted) return;

    Staff? selectedStaff = staffAsync.isNotEmpty ? staffAsync.first : null;
    String status = 'present';
    final dateController = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);

    final marked = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Mark Attendance'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<Staff>(
                  initialValue: selectedStaff,
                  decoration: const InputDecoration(labelText: 'Staff'),
                  items: staffAsync.map((s) => DropdownMenuItem(value: s, child: Text(s.fullName))).toList(),
                  onChanged: (v) => setState(() => selectedStaff = v),
                ),
                const SizedBox(height: 8),
                TextField(controller: dateController, decoration: const InputDecoration(labelText: 'Date')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: _statuses.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setState(() => status = v ?? status),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                if (selectedStaff == null) return;
                try {
                  await ref.read(attendanceRepositoryProvider).mark(
                        staffId: selectedStaff!.id,
                        date: dateController.text.trim(),
                        status: status,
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

    if (marked == true) ref.invalidate(attendanceSummaryProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(attendanceSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMarkDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(attendanceSummaryProvider.future),
        child: AsyncListView<AttendanceSummaryRow>(
          asyncValue: summaryAsync,
          emptyIcon: Icons.event_available_outlined,
          emptyMessage: 'No attendance marked this month yet.',
          itemBuilder: (context, row) => ListTile(
            title: Text(row.staffName),
            subtitle: Text('Present: ${row.present} · Absent: ${row.absent} · Late: ${row.late} · Leave: ${row.leave}'),
          ),
        ),
      ),
    );
  }
}
