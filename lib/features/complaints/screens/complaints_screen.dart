import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/complaint.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/icon_tile.dart';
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
          emptyIcon: LucideIcons.triangle_exclamation_point,
          emptyMessage: 'No complaints yet.',
          separator: false,
          itemBuilder: (context, complaint) => AppListCard(
            leading: IconTile(
              icon: LucideIcons.triangle_exclamation_point,
              tileColor: complaint.status == 'open' || complaint.status == 'pending' ? TileColor.red : TileColor.slate,
            ),
            title: complaint.subject,
            subtitle: '${complaint.tenantName} · ${complaint.category}',
            trailing: StatusChip(label: complaint.statusLabel, color: statusColor(context, complaint.status)),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => ComplaintDetailScreen(complaintId: complaint.id)))
                .then((_) => ref.invalidate(complaintsProvider)),
          ),
        ),
      ),
    );
  }
}
