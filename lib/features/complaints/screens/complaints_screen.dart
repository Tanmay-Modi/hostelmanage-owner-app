import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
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
        child: complaintsAsync.when(
          data: (complaints) {
            if (complaints.isEmpty) {
              return ListView(
                children: const [
                  Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No complaints yet.'))),
                ],
              );
            }
            return ListView.separated(
              itemCount: complaints.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final complaint = complaints[index];
                return ListTile(
                  title: Text(complaint.subject),
                  subtitle: Text('${complaint.tenantName} · ${complaint.category}'),
                  trailing: StatusChip(label: complaint.statusLabel, color: statusColor(complaint.status)),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => ComplaintDetailScreen(complaintId: complaint.id)))
                      .then((_) => ref.invalidate(complaintsProvider)),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Could not load complaints: $error')),
        ),
      ),
    );
  }
}
