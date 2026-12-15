import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/utils/error_message.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';

final _complaintDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(complaintRepositoryProvider).get(id);
});

class ComplaintDetailScreen extends ConsumerStatefulWidget {
  const ComplaintDetailScreen({super.key, required this.complaintId});

  final String complaintId;

  @override
  ConsumerState<ComplaintDetailScreen> createState() => _ComplaintDetailScreenState();
}

class _ComplaintDetailScreenState extends ConsumerState<ComplaintDetailScreen> {
  final _replyController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _refresh() => ref.invalidate(_complaintDetailProvider(widget.complaintId));

  Future<void> _sendReply() async {
    final message = _replyController.text.trim();
    if (message.isEmpty) return;

    setState(() => _busy = true);
    try {
      await ref.read(complaintRepositoryProvider).reply(widget.complaintId, message);
      _replyController.clear();
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _assign() => _updateStatus('in_progress');
  Future<void> _close() => _updateStatus('closed');

  Future<void> _resolve() async {
    final controller = TextEditingController();
    final resolution = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resolve complaint'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Resolution notes')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Resolve')),
        ],
      ),
    );
    if (resolution == null || resolution.isEmpty) return;
    await _updateStatus('resolved', resolution: resolution);
  }

  Future<void> _updateStatus(String status, {String? resolution}) async {
    setState(() => _busy = true);
    try {
      await ref.read(complaintRepositoryProvider).updateStatus(widget.complaintId, status, resolution: resolution);
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final complaintAsync = ref.watch(_complaintDetailProvider(widget.complaintId));

    return Scaffold(
      appBar: AppBar(title: const Text('Complaint')),
      body: complaintAsync.when(
        data: (complaint) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(complaint.subject, style: Theme.of(context).textTheme.titleLarge)),
                        StatusChip(label: complaint.statusLabel, color: statusColor(context, complaint.status)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${complaint.tenantName} · ${complaint.category}', style: TextStyle(color: context.colors.textSecondary)),
                    const SizedBox(height: 16),
                    if (complaint.description != null) Text(complaint.description!),
                    if (complaint.resolution != null) ...[
                      const SizedBox(height: 16),
                      Text('Resolution', style: Theme.of(context).textTheme.titleSmall),
                      Text(complaint.resolution!),
                    ],
                    const SizedBox(height: 20),
                    if (_busy)
                      const Center(child: CircularProgressIndicator())
                    else if (complaint.status == 'open' || complaint.status == 'in_progress')
                      Wrap(
                        spacing: 8,
                        children: [
                          if (complaint.status == 'open') OutlinedButton(onPressed: _assign, child: const Text('Start Working')),
                          ElevatedButton(onPressed: _resolve, child: const Text('Resolve')),
                          OutlinedButton(onPressed: _close, child: const Text('Close')),
                        ],
                      ),
                    const SizedBox(height: 20),
                    Text('Replies', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    ...complaint.replies.map((r) => Align(
                          alignment: r.fromOwner ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(10),
                            constraints: const BoxConstraints(maxWidth: 280),
                            decoration: BoxDecoration(
                              color: r.fromOwner ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1) : context.colors.sunken,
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
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load complaint.'))),
      ),
    );
  }
}
