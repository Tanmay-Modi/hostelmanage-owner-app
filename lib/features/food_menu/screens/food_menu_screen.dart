import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/food_menu_item.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'food_menu_form_screen.dart';

class FoodMenuScreen extends ConsumerWidget {
  const FoodMenuScreen({super.key});

  Future<void> _openForm(BuildContext context, WidgetRef ref, {FoodMenuItem? existing}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => FoodMenuFormScreen(existing: existing)),
    );
    if (saved == true) ref.invalidate(foodMenuProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(foodMenuProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Food Menu')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(foodMenuProvider.future),
        child: AsyncListView<FoodMenuItem>(
          asyncValue: itemsAsync,
          emptyIcon: Icons.restaurant_menu_outlined,
          emptyMessage: 'No menu items yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, item) => AppListCard(
            leading: AppListIcon(
              icon: item.isVeg ? Icons.eco_outlined : Icons.set_meal_outlined,
              color: item.isVeg ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
            ),
            title: item.itemName,
            subtitle: '${mealTypes[item.mealType] ?? item.mealType} · ${item.daysOfWeek.join(', ')}',
            onTap: () => _openForm(context, ref, existing: item),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusChip(label: item.status, color: statusColor(item.status)),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () async {
                    final confirmed = await confirmDelete(context, title: 'Remove "${item.itemName}"?');
                    if (!confirmed) return;
                    await ref.read(foodMenuRepositoryProvider).delete(item.id);
                    ref.invalidate(foodMenuProvider);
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
