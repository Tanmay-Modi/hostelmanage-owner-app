import 'package:flutter/material.dart';
import '../../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/hostel_rule.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import 'hostel_rule_form_screen.dart';
import '../../../core/l10n/l10n.dart';

class HostelRulesScreen extends ConsumerWidget {
  const HostelRulesScreen({super.key});

  Future<void> _openForm(BuildContext context, WidgetRef ref, {HostelRule? rule}) async {
    final providers = context.providers;
    final saved = await Navigator.of(context).push<bool>(
      HmPageRoute(hideTabBar: true, builder: (_) => HostelRuleFormScreen(rule: rule)),
    );
    if (saved == true) providers.invalidate(hostelRulesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(hostelRulesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Hostel Rules'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const HmIcon('plus'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(hostelRulesProvider.future),
        child: AsyncListView<HostelRule>(
          asyncValue: rulesAsync,
          emptyIcon: Icons.rule_outlined,
          emptyMessage: tr('No hostel rules yet. Tap + to add one.'),
          separator: false,
          itemBuilder: (context, rule) => AppListCard(
            leading: AppListIcon(icon: Icons.rule_outlined, color: rule.isActive ? Colors.deepPurple : Colors.grey),
            title: rule.title,
            subtitle: rule.description,
            onTap: () => _openForm(context, ref, rule: rule),
            trailing: PopupMenuButton<String>(
              onSelected: (action) async {
                final providers = context.providers;
                final repo = ref.read(hostelRuleRepositoryProvider);
                switch (action) {
                  case 'toggle':
                    await repo.toggle(rule.id);
                  case 'up':
                    await repo.moveUp(rule.id);
                  case 'down':
                    await repo.moveDown(rule.id);
                  case 'delete':
                    final confirmed = await confirmDelete(context, title: tr('Delete "{0}"?', [rule.title]));
                    if (!confirmed) return;
                    await repo.delete(rule.id);
                }
                providers.invalidate(hostelRulesProvider);
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'toggle', child: Text(rule.isActive ? tr('Deactivate') : tr('Activate'))),
                PopupMenuItem(value: 'up', child: Text(tr('Move Up'))),
                PopupMenuItem(value: 'down', child: Text(tr('Move Down'))),
                PopupMenuItem(value: 'delete', child: Text(tr('Delete'))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
