import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/hostel_rule.dart';
import '../../../shared/widgets/empty_state.dart';

class HostelRulesScreen extends ConsumerWidget {
  const HostelRulesScreen({super.key});

  Future<void> _showForm(BuildContext context, WidgetRef ref, {HostelRule? rule}) async {
    final titleController = TextEditingController(text: rule?.title);
    final descController = TextEditingController(text: rule?.description);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(rule == null ? 'Add Rule' : 'Edit Rule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: AppSpacing.sm),
            TextField(controller: descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              try {
                final propertyId = await ref.read(myFirstPropertyIdProvider.future);
                if (rule == null) {
                  if (propertyId == null) return;
                  await ref.read(hostelRuleRepositoryProvider).create(propertyId, titleController.text.trim(), descController.text.trim());
                } else {
                  await ref.read(hostelRuleRepositoryProvider).update(rule.id, titleController.text.trim(), descController.text.trim());
                }
                if (ctx.mounted) Navigator.pop(ctx, true);
              } on ApiException catch (e) {
                if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.displayMessage)));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) ref.invalidate(hostelRulesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(hostelRulesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Hostel Rules')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(hostelRulesProvider.future),
        child: AsyncListView<HostelRule>(
          asyncValue: rulesAsync,
          emptyIcon: Icons.rule_outlined,
          emptyMessage: 'No hostel rules yet. Tap + to add one.',
          itemBuilder: (context, rule) => ListTile(
            title: Text(rule.title, style: TextStyle(decoration: rule.isActive ? null : TextDecoration.lineThrough)),
            subtitle: Text(rule.description),
            onTap: () => _showForm(context, ref, rule: rule),
            trailing: PopupMenuButton<String>(
              onSelected: (action) async {
                final repo = ref.read(hostelRuleRepositoryProvider);
                switch (action) {
                  case 'toggle':
                    await repo.toggle(rule.id);
                  case 'up':
                    await repo.moveUp(rule.id);
                  case 'down':
                    await repo.moveDown(rule.id);
                  case 'delete':
                    await repo.delete(rule.id);
                }
                ref.invalidate(hostelRulesProvider);
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'toggle', child: Text(rule.isActive ? 'Deactivate' : 'Activate')),
                const PopupMenuItem(value: 'up', child: Text('Move Up')),
                const PopupMenuItem(value: 'down', child: Text('Move Down')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
