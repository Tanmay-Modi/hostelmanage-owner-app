import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/status_chip.dart';
import 'visitor_request_detail_screen.dart';

class VisitorRequestsScreen extends ConsumerWidget {
  const VisitorRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(visitorRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Visitor Requests')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(visitorRequestsProvider.future),
        child: requestsAsync.when(
          data: (requests) {
            if (requests.isEmpty) {
              return ListView(
                children: const [
                  Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No visitor requests yet.'))),
                ],
              );
            }
            return ListView.separated(
              itemCount: requests.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final request = requests[index];
                return ListTile(
                  title: Text('${request.visitorName} → ${request.tenantName}'),
                  subtitle: Text('${request.visitDate} · ${request.arrivalTime}-${request.departureTime}'),
                  trailing: StatusChip(label: request.status, color: statusColor(request.status)),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => VisitorRequestDetailScreen(requestId: request.id)))
                      .then((_) => ref.invalidate(visitorRequestsProvider)),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Could not load visitor requests: $error')),
        ),
      ),
    );
  }
}
