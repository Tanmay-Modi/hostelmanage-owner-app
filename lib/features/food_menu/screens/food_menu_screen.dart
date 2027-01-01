import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/food_menu_item.dart';
import '../../../shared/ui/ui.dart';
import '../../operations/screens/operations_screen.dart' show kMeals, todaysItems;
import 'food_menu_form_screen.dart';
import '../../../core/l10n/l10n.dart';

/// `SCREENS.food` — day strip + one card per meal, built from the menu items.
class FoodMenuScreen extends ConsumerStatefulWidget {
  const FoodMenuScreen({super.key});

  @override
  ConsumerState<FoodMenuScreen> createState() => _FoodMenuScreenState();
}

class _FoodMenuScreenState extends ConsumerState<FoodMenuScreen> {
  late DateTime _day = _today();

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  Future<void> _openForm({FoodMenuItem? existing}) async {
    final providers = context.providers;
    final saved = await hmPush<bool>(context, FoodMenuFormScreen(existing: existing), form: true);
    if (saved == true) {
      providers.invalidate(foodMenuProvider);
      if (mounted) showToast(context, tr('Menu updated'));
    }
  }

  Future<void> _delete(FoodMenuItem item) async {
    final providers = context.providers;
    final ok = await confirmDialog(context, title: tr('Remove “{0}”?', [item.itemName]), message: tr('It will no longer show on the tenants’ menu.'), ok: tr('Remove'), icon: 'trash');
    if (!ok || !mounted) return;
    final done = await runGuarded(context, () => ref.read(foodMenuRepositoryProvider).delete(item.id), success: tr('Removed from menu'));
    if (done) providers.invalidate(foodMenuProvider);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final async = ref.watch(foodMenuProvider);
    final all = async.valueOrNull ?? const <FoodMenuItem>[];
    final today = _today();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final veg = all.isNotEmpty && all.every((m) => m.isVeg);

    Widget content;
    if (async.isLoading && !async.hasValue) {
      content = const SkeletonList(rows: 4, header: false);
    } else if (async.hasError && !async.hasValue) {
      content = ErrorCard(what: 'the menu', onRetry: () => ref.invalidate(foodMenuProvider));
    } else if (all.isEmpty) {
      content = EmptyCard(
        kind: 'food',
        title: tr('No menu yet'),
        message: tr('Add dishes for breakfast, lunch, snacks and dinner. Tenants see them in their app.'),
        action: HmButton(label: tr('Add a dish'), icon: 'plus', size: BtnSize.sm, onTap: _openForm),
      );
    } else {
      content = Column(children: [
        for (final (i, m) in kMeals.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          FadeInUp(
            delay: staggerDelay(i),
            child: _MealCard(
              meal: m,
              items: todaysItems(all, m.$1, day: _day),
              inactive: all.where((x) => x.mealType.toLowerCase() == m.$1 && x.status == 'inactive').length,
              onEdit: (it) => _openForm(existing: it),
              onDelete: _delete,
            ),
          ),
        ],
      ]);
    }

    return HmScreen(
      title: tr('Food & mess'),
      hideTabBar: true,
      subtitle: async.hasValue && all.isNotEmpty ? Text('${plural(all.where((m) => m.status != 'inactive').length, 'dish')}${veg ? tr(' · Veg') : ''}'.replaceAll('dishs', 'dishes')) : null,
      right: [HmIconButton(icon: 'plus', iconSize: 24, sw: 2, onTap: _openForm, semanticLabel: tr('Add dish'))],
      onRefresh: () async {
        ref.invalidate(foodMenuProvider);
        await ref.read(foodMenuProvider.future);
      },
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(children: [
            for (var i = 0; i < 7; i++)
              Padding(
                padding: EdgeInsets.only(right: i < 6 ? 8 : 0),
                child: _DayChip(
                  day: monday.add(Duration(days: i)),
                  on: monday.add(Duration(days: i)) == _day,
                  onTap: () => setState(() => _day = monday.add(Duration(days: i))),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        content,
        if (all.isNotEmpty) ...[
          const SizedBox(height: 16),
          HmCard(
            child: Row(children: [
              const HmTile(icon: 'checkCircle', tone: Tone.green),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr('Tenants see this menu in their app'), style: hmText(15, w: 600, color: c.text)),
                  Text(tr('Changes show up as soon as you save them.'), style: T.small(context, color: c.text2)),
                ]),
              ),
            ]),
          ),
        ],
      ],
    );
  }
}

/// `.menu-day`.
class _DayChip extends StatelessWidget {
  const _DayChip({required this.day, required this.on, required this.onTap});
  final DateTime day;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      button: true,
      selected: on,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.press,
          width: 56,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: on ? c.btnDarkBg : c.card, borderRadius: BorderRadius.circular(18), boxShadow: on ? const [] : c.sh1),
          child: Column(children: [
            Text(kShortDays[day.weekday - 1], style: hmText(12, w: 600, color: on ? c.btnDarkFg.withValues(alpha: .75) : c.text2)),
            const SizedBox(height: 2),
            Text('${day.day}', style: hmText(18, w: 800, color: on ? c.btnDarkFg : c.text, tabular: true)),
          ]),
        ),
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal, required this.items, required this.inactive, required this.onEdit, required this.onDelete});
  final (String, String, String, Tone) meal;
  final List<FoodMenuItem> items;
  final int inactive;
  final ValueChanged<FoodMenuItem> onEdit;
  final ValueChanged<FoodMenuItem> onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HmCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          HmTile(icon: meal.$3, tone: meal.$4),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(meal.$2, style: hmText(15, w: 700, color: c.text)),
              Text(items.isEmpty ? tr('Nothing planned') : plural(items.length, 'item'), style: T.xs(context, color: c.text2)),
            ]),
          ),
        ]),
        if (items.isEmpty)
          Padding(padding: const EdgeInsets.only(top: 10), child: Text(tr('No dishes for this day.'), style: hmText(14.5, color: c.text3)))
        else
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(children: [
              for (final it in items)
                Pressable(
                  onTap: () => onEdit(it),
                  onLongPress: () => onDelete(it),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(border: Border.all(color: it.isVeg ? c.successFill : c.dangerFill, width: 1.5), borderRadius: BorderRadius.circular(3)),
                        child: Center(child: Container(width: 6, height: 6, decoration: BoxDecoration(color: it.isVeg ? c.successFill : c.dangerFill, shape: BoxShape.circle))),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(it.itemName, style: hmText(14.5, color: c.text))),
                      HmIcon('edit', size: 16, color: c.text3),
                    ]),
                  ),
                ),
            ]),
          ),
      ]),
    );
  }
}
