import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/food_menu_item.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../core/l10n/l10n.dart';

Map<String, String> get mealTypes => {'breakfast': tr('Breakfast'), 'lunch': tr('Lunch'), 'dinner': tr('Dinner'), 'snacks': tr('Snacks')};
const weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class FoodMenuFormScreen extends ConsumerStatefulWidget {
  const FoodMenuFormScreen({super.key, this.existing});

  final FoodMenuItem? existing;

  @override
  ConsumerState<FoodMenuFormScreen> createState() => _FoodMenuFormScreenState();
}

class _FoodMenuFormScreenState extends ConsumerState<FoodMenuFormScreen> {
  late final _nameController = TextEditingController(text: widget.existing?.itemName ?? '');
  late String _mealType = widget.existing?.mealType ?? 'lunch';
  late bool _isVeg = widget.existing?.isVeg ?? true;
  late String _status = widget.existing?.status ?? 'active';
  late final Set<String> _selectedDays = {...?widget.existing?.daysOfWeek};
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      if (widget.existing == null) {
        final propertyId = await ref.read(myFirstPropertyIdProvider.future);
        if (propertyId == null) return;
        await ref.read(foodMenuRepositoryProvider).create(
              propertyId: propertyId,
              itemName: _nameController.text.trim(),
              mealType: _mealType,
              isVeg: _isVeg,
              daysOfWeek: _selectedDays.toList(),
            );
      } else {
        await ref.read(foodMenuRepositoryProvider).update(
              id: widget.existing!.id,
              itemName: _nameController.text.trim(),
              mealType: _mealType,
              status: _status,
              isVeg: _isVeg,
              daysOfWeek: _selectedDays.toList(),
            );
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppFormScaffold(
      title: widget.existing == null ? tr('Add Menu Item') : tr('Edit Menu Item'),
      isSaving: _saving,
      onSave: _save,
      children: [
        TextField(controller: _nameController, decoration: InputDecoration(labelText: tr('Item name'))),
        formFieldGap,
        DropdownButtonFormField<String>(
          initialValue: _mealType,
          decoration: InputDecoration(labelText: tr('Meal')),
          items: mealTypes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => _mealType = v ?? _mealType),
        ),
        if (widget.existing != null) ...[
          formFieldGap,
          DropdownButtonFormField<String>(
            initialValue: _status,
            decoration: InputDecoration(labelText: tr('Status')),
            items: [
              DropdownMenuItem(value: 'active', child: Text(tr('Active'))),
              DropdownMenuItem(value: 'inactive', child: Text(tr('Inactive'))),
            ],
            onChanged: (v) => setState(() => _status = v ?? _status),
          ),
        ],
        formFieldGap,
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(tr('Vegetarian')),
          value: _isVeg,
          onChanged: (v) => setState(() => _isVeg = v),
        ),
        FormSectionLabel(tr('Days served')),
        Wrap(
          spacing: 6,
          children: weekDays
              .map((d) => FilterChip(
                    label: Text(tr(d)),
                    selected: _selectedDays.contains(d),
                    onSelected: (sel) => setState(() => sel ? _selectedDays.add(d) : _selectedDays.remove(d)),
                  ))
              .toList(),
        ),
      ],
    );
  }
}
