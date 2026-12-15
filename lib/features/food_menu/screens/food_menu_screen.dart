import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/food_menu_item.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/icon_tile.dart';
import 'food_menu_form_screen.dart';

const _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _mealOrder = ['breakfast', 'lunch', 'snacks', 'dinner'];

class FoodMenuScreen extends ConsumerStatefulWidget {
  const FoodMenuScreen({super.key});

  @override
  ConsumerState<FoodMenuScreen> createState() => _FoodMenuScreenState();
}

class _FoodMenuScreenState extends ConsumerState<FoodMenuScreen> {
  late String _selectedDay = _weekDays[DateTime.now().weekday - 1];

  Future<void> _openForm({FoodMenuItem? existing}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => FoodMenuFormScreen(existing: existing)),
    );
    if (saved == true) ref.invalidate(foodMenuProvider);
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(foodMenuProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Food Menu')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(LucideIcons.plus),
      ),
      body: itemsAsync.when(
        data: (items) {
          final forDay = items.where((i) => i.daysOfWeek.contains(_selectedDay)).toList();
          final byMeal = <String, List<FoodMenuItem>>{for (final m in _mealOrder) m: []};
          for (final item in forDay) {
            (byMeal[item.mealType] ??= []).add(item);
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(foodMenuProvider),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              children: [
                SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: _weekDays.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final colors = context.colors;
                      final day = _weekDays[index];
                      final active = day == _selectedDay;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedDay = day),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 52,
                          decoration: BoxDecoration(
                            color: active ? colors.primary : colors.sunken,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            day,
                            style: TextStyle(
                              color: active ? Colors.white : colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (forDay.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                    child: EmptyState(icon: LucideIcons.utensils, message: 'No menu items for this day yet.'),
                  )
                else
                  for (final meal in _mealOrder)
                    if (byMeal[meal]!.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 4),
                        child: Text(_mealLabel(meal), style: Theme.of(context).textTheme.labelSmall),
                      ),
                      for (final item in byMeal[meal]!)
                        AppListCard(
                          leading: IconTile(
                            icon: LucideIcons.utensils,
                            tileColor: item.isVeg ? TileColor.green : TileColor.red,
                          ),
                          title: item.itemName,
                          subtitle: item.allergens != null && item.allergens!.isNotEmpty ? 'Contains: ${item.allergens}' : null,
                          onTap: () => _openForm(existing: item),
                          trailing: IconButton(
                            icon: const Icon(LucideIcons.trash, size: 20),
                            onPressed: () async {
                              final confirmed = await confirmDelete(context, title: 'Remove "${item.itemName}"?');
                              if (!confirmed) return;
                              await ref.read(foodMenuRepositoryProvider).delete(item.id);
                              ref.invalidate(foodMenuProvider);
                            },
                          ),
                        ),
                    ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Center(child: EmptyState(icon: LucideIcons.utensils, message: 'Could not load the food menu.')),
      ),
    );
  }

  String _mealLabel(String meal) => switch (meal) {
        'breakfast' => 'Breakfast',
        'lunch' => 'Lunch',
        'snacks' => 'Snacks',
        'dinner' => 'Dinner',
        _ => meal,
      };
}
