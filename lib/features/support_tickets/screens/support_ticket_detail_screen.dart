import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/utils/error_message.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';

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
    final message = _replyController.text.trim();
    if (message.isEmpty) return;

    setState(() => _busy = true);
    try {
      await ref.read(supportTicketRepositoryProvider).reply(widget.ticketId, message);
      _replyController.clear();
      ref.invalidate(_supportTicketDetailProvider(widget.ticketId));
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketAsync = ref.watch(_supportTicketDetailProvider(widget.ticketId));

    return Scaffold(
      appBar: AppBar(title: const Text('Support Ticket')),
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
                        StatusChip(label: ticket.status, color: statusColor(context, ticket.status)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (ticket.description != null) Text(ticket.description!),
                    const SizedBox(height: 20),
                    Text('Replies', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...ticket.replies.map((r) => Align(
                          alignment: r.fromSuperAdmin ? Alignment.centerLeft : Alignment.centerRight,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(10),
                            constraints: const BoxConstraints(maxWidth: 280),
                            decoration: BoxDecoration(
                              color: r.fromSuperAdmin ? context.colors.sunken : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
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
                          decoration: const InputDecoration(hintText: 'Write a reply...'),
                        ),
                      ),
                      IconButton(icon: const Icon(LucideIcons.send), onPressed: _busy ? null : _sendReply),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load ticket.'))),
      ),
    );
  }
}
