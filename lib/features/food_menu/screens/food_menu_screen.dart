import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/food_menu_item.dart';
import '../../../shared/widgets/empty_state.dart';

const _mealTypes = {'breakfast': 'Breakfast', 'lunch': 'Lunch', 'dinner': 'Dinner', 'snacks': 'Snacks'};
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class FoodMenuScreen extends ConsumerWidget {
  const FoodMenuScreen({super.key});

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    String mealType = 'lunch';
    bool isVeg = true;
    final selectedDays = <String>{};

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Menu Item'),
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
                  final propertyId = await ref.read(myFirstPropertyIdProvider.future);
                  if (propertyId == null) return;
                  await ref.read(foodMenuRepositoryProvider).create(
                        propertyId: propertyId,
                        itemName: nameController.text.trim(),
                        mealType: mealType,
                        isVeg: isVeg,
                        daysOfWeek: selectedDays.toList(),
                      );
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

    if (created == true) ref.invalidate(foodMenuProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(foodMenuProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Food Menu')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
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
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () async {
                await ref.read(foodMenuRepositoryProvider).delete(item.id);
                ref.invalidate(foodMenuProvider);
              },
            ),
          ),
        ),
      ),
    );
  }
}
