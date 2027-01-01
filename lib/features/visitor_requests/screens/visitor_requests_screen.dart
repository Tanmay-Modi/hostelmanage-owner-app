import 'package:flutter/material.dart';
import '../../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/visitor_request.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'visitor_request_detail_screen.dart';
import '../../../core/l10n/l10n.dart';

class VisitorRequestsScreen extends ConsumerWidget {
  const VisitorRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(visitorRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Visitor Requests'))),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(visitorRequestsProvider.future),
        child: AsyncListView<VisitorRequest>(
          asyncValue: requestsAsync,
          emptyIcon: Icons.how_to_reg_outlined,
          emptyMessage: tr('No visitor requests yet.'),
          separator: false,
          itemBuilder: (context, request) => AppListCard(
            leading: const AppListIcon(icon: Icons.how_to_reg_outlined),
            title: '${request.visitorName} → ${request.tenantName}',
            subtitle: '${request.visitDate} · ${request.arrivalTime}-${request.departureTime}',
            trailing: StatusChip(label: request.status, color: statusColor(request.status)),
            onTap: () => Navigator.of(context)
                .push(HmPageRoute(hideTabBar: true, builder: (_) => VisitorRequestDetailScreen(requestId: request.id)))
                .then((_) => ref.invalidate(visitorRequestsProvider)),
          ),
        ),
      ),
    );
  }
}
