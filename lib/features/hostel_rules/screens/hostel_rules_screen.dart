import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/hostel_rule.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import 'hostel_rule_form_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';

class HostelRulesScreen extends ConsumerWidget {
  const HostelRulesScreen({super.key});

  Future<void> _openForm(BuildContext context, WidgetRef ref, {HostelRule? rule}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => HostelRuleFormScreen(rule: rule)),
    );
    if (saved == true) ref.invalidate(hostelRulesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(hostelRulesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Hostel Rules')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(hostelRulesProvider.future),
        child: AsyncListView<HostelRule>(
          asyncValue: rulesAsync,
          emptyIcon: LucideIcons.scroll_text,
          emptyMessage: 'No hostel rules yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, rule) => AppListCard(
            leading: AppListIcon(icon: LucideIcons.scroll_text, color: rule.isActive ? context.colors.violet : context.colors.textSecondary),
            title: rule.title,
            subtitle: rule.description,
            onTap: () => _openForm(context, ref, rule: rule),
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
                    final confirmed = await confirmDelete(context, title: 'Delete "${rule.title}"?');
                    if (!confirmed) return;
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
