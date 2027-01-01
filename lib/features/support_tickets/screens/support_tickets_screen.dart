import 'package:flutter/material.dart';
import '../../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/support_ticket.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'support_ticket_detail_screen.dart';
import 'support_ticket_form_screen.dart';
import '../../../core/l10n/l10n.dart';

class SupportTicketsScreen extends ConsumerWidget {
  const SupportTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(supportTicketsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Support Tickets'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final providers = context.providers;
          final created = await Navigator.of(context).push<bool>(HmPageRoute(hideTabBar: true, builder: (_) => const SupportTicketFormScreen()));
          if (created == true) providers.invalidate(supportTicketsProvider);
        },
        child: const HmIcon('plus'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(supportTicketsProvider.future),
        child: AsyncListView<SupportTicket>(
          asyncValue: ticketsAsync,
          onLoadMore: () => ref.read(supportTicketsProvider.notifier).loadMore(),
          emptyIcon: Icons.support_agent_outlined,
          emptyMessage: tr('No support tickets yet. Tap + to raise one.'),
          separator: false,
          itemBuilder: (context, ticket) => AppListCard(
            leading: const AppListIcon(icon: Icons.support_agent_outlined),
            title: ticket.title,
            subtitle: tr('Priority: {0}', [supportTicketPriorities[ticket.priority] ?? ticket.priority]),
            trailing: StatusChip(label: ticket.status, color: statusColor(ticket.status)),
            onTap: () => Navigator.of(context)
                .push(HmPageRoute(hideTabBar: true, builder: (_) => SupportTicketDetailScreen(ticketId: ticket.id)))
                .then((_) => ref.invalidate(supportTicketsProvider)),
          ),
        ),
      ),
    );
  }
}
