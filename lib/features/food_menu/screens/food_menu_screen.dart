import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/food_menu_item.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';

const _mealTypes = {'breakfast': 'Breakfast', 'lunch': 'Lunch', 'dinner': 'Dinner', 'snacks': 'Snacks'};
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class FoodMenuScreen extends ConsumerWidget {
  const FoodMenuScreen({super.key});

  Future<void> _showFormDialog(BuildContext context, WidgetRef ref, {FoodMenuItem? existing}) async {
    final nameController = TextEditingController(text: existing?.itemName ?? '');
    String mealType = existing?.mealType ?? 'lunch';
    bool isVeg = existing?.isVeg ?? true;
    String status = existing?.status ?? 'active';
    final selectedDays = <String>{...?existing?.daysOfWeek};

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Add Menu Item' : 'Edit Menu Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Item name')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: mealType,
                  decoration: const InputDecoration(labelText: 'Meal'),
                  items: _mealTypes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setState(() => mealType = v ?? mealType),
                ),
                if (existing != null) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                      DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                    ],
                    onChanged: (v) => setState(() => status = v ?? status),
                  ),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Vegetarian'),
                  value: isVeg,
                  onChanged: (v) => setState(() => isVeg = v),
                ),
                Wrap(
                  spacing: 4,
                  children: _days
                      .map((d) => FilterChip(
                            label: Text(d),
                            selected: selectedDays.contains(d),
                            onSelected: (sel) => setState(() => sel ? selectedDays.add(d) : selectedDays.remove(d)),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            TextButton(
              onPressed: () async {
                try {
                  if (existing == null) {
                    final propertyId = await ref.read(myFirstPropertyIdProvider.future);
                    if (propertyId == null) return;
                    await ref.read(foodMenuRepositoryProvider).create(
                          propertyId: propertyId,
                          itemName: nameController.text.trim(),
                          mealType: mealType,
                          isVeg: isVeg,
                          daysOfWeek: selectedDays.toList(),
                        );
                  } else {
                    await ref.read(foodMenuRepositoryProvider).update(
                          id: existing.id,
                          itemName: nameController.text.trim(),
                          mealType: mealType,
                          status: status,
                          isVeg: isVeg,
                          daysOfWeek: selectedDays.toList(),
                        );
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
      ),
    );

    if (saved == true) ref.invalidate(foodMenuProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(foodMenuProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Food Menu')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(foodMenuProvider.future),
        child: AsyncListView<FoodMenuItem>(
          asyncValue: itemsAsync,
          emptyIcon: Icons.restaurant_menu_outlined,
          emptyMessage: 'No menu items yet. Tap + to add one.',
          itemBuilder: (context, item) => ListTile(
            leading: Icon(item.isVeg ? Icons.eco_outlined : Icons.set_meal_outlined, color: item.isVeg ? Colors.green : Colors.red),
            title: Text(item.itemName),
            subtitle: Text('${_mealTypes[item.mealType] ?? item.mealType} · ${item.daysOfWeek.join(', ')}'),
            onTap: () => _showFormDialog(context, ref, existing: item),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusChip(label: item.status, color: statusColor(item.status)),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () async {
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
