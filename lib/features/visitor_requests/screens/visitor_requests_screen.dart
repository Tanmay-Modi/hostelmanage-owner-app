import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/visitor_request.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'visitor_request_detail_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class VisitorRequestsScreen extends ConsumerWidget {
  const VisitorRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(visitorRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Visitor Requests')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(visitorRequestsProvider.future),
        child: AsyncListView<VisitorRequest>(
          asyncValue: requestsAsync,
          emptyIcon: LucideIcons.user_check,
          emptyMessage: 'No visitor requests yet.',
          separator: false,
          itemBuilder: (context, request) => AppListCard(
            leading: const AppListIcon(icon: LucideIcons.user_check),
            title: '${request.visitorName} → ${request.tenantName}',
            subtitle: '${request.visitDate} · ${request.arrivalTime}-${request.departureTime}',
            trailing: StatusChip(label: request.status, color: statusColor(context, request.status)),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => VisitorRequestDetailScreen(requestId: request.id)))
                .then((_) => ref.invalidate(visitorRequestsProvider)),
          ),
        ),
      ),
    );
  }
}
