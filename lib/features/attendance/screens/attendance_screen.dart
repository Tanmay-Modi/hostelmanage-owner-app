import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/attendance_summary.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import 'attendance_form_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(attendanceSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const AttendanceFormScreen()));
          if (saved == true) ref.invalidate(attendanceSummaryProvider);
        },
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(attendanceSummaryProvider.future),
        child: AsyncListView<AttendanceSummaryRow>(
          asyncValue: summaryAsync,
          emptyIcon: LucideIcons.calendar_check,
          emptyMessage: 'No attendance marked this month yet.',
          separator: false,
          itemBuilder: (context, row) => AppListCard(
            leading: const AppListIcon(icon: LucideIcons.calendar_check),
            title: row.staffName,
            subtitle: 'Present: ${row.present} · Absent: ${row.absent} · Late: ${row.late} · Leave: ${row.leave}',
          ),
        ),
      ),
    );
  }
}
