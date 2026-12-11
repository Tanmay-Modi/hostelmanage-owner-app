import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/support_ticket.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'support_ticket_detail_screen.dart';

const _priorities = {'low': 'Low', 'medium': 'Medium', 'high': 'High'};

class SupportTicketsScreen extends ConsumerWidget {
  const SupportTicketsScreen({super.key});

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String priority = 'medium';

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Raise Support Ticket'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 8),
              TextField(controller: descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: _priorities.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (v) => setState(() => priority = v ?? priority),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                try {
                  await ref.read(supportTicketRepositoryProvider).create(
                        title: titleController.text.trim(),
                        description: descController.text.trim(),
                        priority: priority,
                      );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on ApiException catch (e) {
                  if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.displayMessage)));
                }
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );

    if (created == true) ref.invalidate(supportTicketsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketsAsync = ref.watch(supportTicketsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Support Tickets')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(supportTicketsProvider.future),
        child: AsyncListView<SupportTicket>(
          asyncValue: ticketsAsync,
          emptyIcon: Icons.support_agent_outlined,
          emptyMessage: 'No support tickets yet. Tap + to raise one.',
          itemBuilder: (context, ticket) => ListTile(
            title: Text(ticket.title),
            subtitle: Text('Priority: ${_priorities[ticket.priority] ?? ticket.priority}'),
            trailing: StatusChip(label: ticket.status, color: statusColor(ticket.status)),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => SupportTicketDetailScreen(ticketId: ticket.id)))
                .then((_) => ref.invalidate(supportTicketsProvider)),
          ),
        ),
      ),
    );
  }
}
