import 'package:flutter/material.dart';
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/utils/error_message.dart';
import '../../../core/l10n/l10n.dart';

final _supportTicketDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(supportTicketRepositoryProvider).get(id);
});

class SupportTicketDetailScreen extends ConsumerStatefulWidget {
  const SupportTicketDetailScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  ConsumerState<SupportTicketDetailScreen> createState() => _SupportTicketDetailScreenState();
}

class _SupportTicketDetailScreenState extends ConsumerState<SupportTicketDetailScreen> {
  final _replyController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final providers = context.providers;
    final message = _replyController.text.trim();
    if (message.isEmpty) return;

    setState(() => _busy = true);
    try {
      await ref.read(supportTicketRepositoryProvider).reply(widget.ticketId, message);
      _replyController.clear();
      providers.invalidate(_supportTicketDetailProvider(widget.ticketId));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketAsync = ref.watch(_supportTicketDetailProvider(widget.ticketId));

    return Scaffold(
      appBar: AppBar(title: Text(tr('Support Ticket'))),
      body: ticketAsync.when(
        data: (ticket) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(ticket.title, style: Theme.of(context).textTheme.titleLarge)),
                        StatusChip(label: ticket.status, color: statusColor(ticket.status)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (ticket.description != null) Text(ticket.description!),
                    const SizedBox(height: 20),
                    Text(tr('Replies'), style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...ticket.replies.map((r) => Align(
                          alignment: r.fromSuperAdmin ? Alignment.centerLeft : Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(10),
                            constraints: const BoxConstraints(maxWidth: 280),
                            decoration: BoxDecoration(
                              color: r.fromSuperAdmin ? Colors.grey.shade100 : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.author, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                                Text(r.message),
                              ],
                            ),
                          ),
                        )),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _replyController,
                          decoration: InputDecoration(hintText: tr('Write a reply...')),
                        ),
                      ),
                      IconButton(icon: const HmIcon('send'), onPressed: _busy ? null : _sendReply),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, tr('Could not load ticket.')))),
      ),
    );
  }
}
