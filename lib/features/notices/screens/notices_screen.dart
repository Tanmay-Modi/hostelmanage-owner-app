import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/notice.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';

const _noticeTypes = {'general': 'General', 'maintenance': 'Maintenance', 'emergency': 'Emergency', 'event': 'Event'};
const _noticePriorities = {'low': 'Low', 'medium': 'Medium', 'high': 'High'};

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String type = 'general';
    String priority = 'medium';

    final posted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Post Notice'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 8),
                TextField(controller: contentController, maxLines: 3, decoration: const InputDecoration(labelText: 'Content')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: _noticeTypes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: priority,
                  decoration: const InputDecoration(labelText: 'Priority'),
                  items: _noticePriorities.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setState(() => priority = v ?? priority),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                try {
                  final propertyId = await ref.read(myFirstPropertyIdProvider.future);
                  if (propertyId == null) return;
                  await ref.read(noticeRepositoryProvider).create(
                        propertyId: propertyId,
                        title: titleController.text.trim(),
                        content: contentController.text.trim(),
                        type: type,
                        priority: priority,
                      );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } on ApiException catch (e) {
                  if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.displayMessage)));
                }
              },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );

    if (posted == true) ref.invalidate(noticesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notices')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(noticesProvider.future),
        child: AsyncListView<Notice>(
          asyncValue: noticesAsync,
          emptyIcon: Icons.campaign_outlined,
          emptyMessage: 'No notices posted yet. Tap + to post one.',
          itemBuilder: (context, notice) => ListTile(
            title: Text(notice.title),
            subtitle: Text('${_noticeTypes[notice.type] ?? notice.type} · ${_noticePriorities[notice.priority] ?? notice.priority} priority'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusChip(label: notice.isExpired ? 'Expired' : notice.status, color: statusColor(notice.isExpired ? 'expired' : notice.status)),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () async {
                    await ref.read(noticeRepositoryProvider).delete(notice.id);
                    ref.invalidate(noticesProvider);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
