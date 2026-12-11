import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/complaint.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'complaint_detail_screen.dart';

class ComplaintsScreen extends ConsumerWidget {
  const ComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final complaintsAsync = ref.watch(complaintsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Complaints')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(complaintsProvider.future),
        child: AsyncListView<Complaint>(
          asyncValue: complaintsAsync,
          emptyIcon: Icons.report_problem_outlined,
          emptyMessage: 'No complaints yet.',
          separator: false,
          itemBuilder: (context, complaint) => AppListCard(
            leading: const AppListIcon(icon: Icons.report_problem_outlined),
            title: complaint.subject,
            subtitle: '${complaint.tenantName} · ${complaint.category}',
            trailing: StatusChip(label: complaint.statusLabel, color: statusColor(complaint.status)),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => ComplaintDetailScreen(complaintId: complaint.id)))
                .then((_) => ref.invalidate(complaintsProvider)),
          ),
        ),
      ),
    );
  }
}
