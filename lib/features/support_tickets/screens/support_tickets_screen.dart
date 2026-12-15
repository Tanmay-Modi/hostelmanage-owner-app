import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/support_ticket.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'support_ticket_detail_screen.dart';
import 'support_ticket_form_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class SupportTicketsScreen extends ConsumerWidget {
  const SupportTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(supportTicketsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Support Tickets')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const SupportTicketFormScreen()));
          if (created == true) ref.invalidate(supportTicketsProvider);
        },
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(supportTicketsProvider.future),
        child: AsyncListView<SupportTicket>(
          asyncValue: ticketsAsync,
          emptyIcon: LucideIcons.life_buoy,
          emptyMessage: 'No support tickets yet. Tap + to raise one.',
          separator: false,
          itemBuilder: (context, ticket) => AppListCard(
            leading: const AppListIcon(icon: LucideIcons.life_buoy),
            title: ticket.title,
            subtitle: 'Priority: ${supportTicketPriorities[ticket.priority] ?? ticket.priority}',
            trailing: StatusChip(label: ticket.status, color: statusColor(context, ticket.status)),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => SupportTicketDetailScreen(ticketId: ticket.id)))
                .then((_) => ref.invalidate(supportTicketsProvider)),
          ),
        ),
      ),
    );
  }
}
