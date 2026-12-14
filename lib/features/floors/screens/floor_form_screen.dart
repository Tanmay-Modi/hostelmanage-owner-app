import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/floor.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/utils/error_message.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class FloorFormScreen extends ConsumerStatefulWidget {
  const FloorFormScreen({super.key, this.floor});

  final Floor? floor;

  @override
  ConsumerState<FloorFormScreen> createState() => _FloorFormScreenState();
}

class _FloorFormScreenState extends ConsumerState<FloorFormScreen> {
  late final _floorNumber = TextEditingController(text: widget.floor?.floorNumber.toString());
  late final _label = TextEditingController(text: widget.floor?.label);
  late final _description = TextEditingController(text: widget.floor?.description);
  late final _totalRooms = TextEditingController(text: widget.floor?.totalRooms?.toString());
  final Set<String> _selectedAmenityIds = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedAmenityIds.addAll(widget.floor?.amenityIds ?? const []);
  }

  Future<void> _save() async {
    final floorNumber = int.tryParse(_floorNumber.text.trim());
    final label = _label.text.trim();
    if (floorNumber == null || label.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Floor number and label are required.')));
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(floorRepositoryProvider);
      final description = _description.text.trim().isEmpty ? null : _description.text.trim();
      final totalRooms = int.tryParse(_totalRooms.text.trim());

      if (widget.floor == null) {
        await repo.create(
          floorNumber: floorNumber,
          label: label,
          description: description,
          amenityIds: _selectedAmenityIds.toList(),
          totalRooms: totalRooms,
        );
      } else {
        await repo.update(
          widget.floor!.id,
          floorNumber: floorNumber,
          label: label,
          description: description,
          amenityIds: _selectedAmenityIds.toList(),
          totalRooms: totalRooms,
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

  Future<void> _addNewAmenity() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Amenity'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Amenity name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;

    try {
      final amenity = await ref.read(floorAmenityRepositoryProvider).create(name);
      ref.invalidate(floorAmenitiesProvider);
      setState(() => _selectedAmenityIds.add(amenity.id));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final amenitiesAsync = ref.watch(floorAmenitiesProvider);

    return AppFormScaffold(
      title: widget.floor == null ? 'Add Floor' : 'Edit Floor',
      isSaving: _saving,
      onSave: _save,
      children: [
        TextField(
          controller: _floorNumber,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Floor number', hintText: 'e.g. 0 for Ground, 1, 2...'),
        ),
        formFieldGap,
        TextField(controller: _label, decoration: const InputDecoration(labelText: 'Label', hintText: 'e.g. Ground Floor')),
        formFieldGap,
        TextField(controller: _totalRooms, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total rooms (optional)')),
        formFieldGap,
        TextField(controller: _description, maxLines: 3, decoration: const InputDecoration(labelText: 'Description (optional)')),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Amenities', style: TextStyle(fontWeight: FontWeight.w600)),
            TextButton.icon(onPressed: _addNewAmenity, icon: const Icon(LucideIcons.plus, size: 18), label: const Text('New')),
          ],
        ),
        amenitiesAsync.when(
          data: (amenities) => Wrap(
            spacing: 8,
            runSpacing: 4,
            children: amenities.map((a) {
              final selected = _selectedAmenityIds.contains(a.id);
              return FilterChip(
                label: Text('${a.icon} ${a.name}'),
                selected: selected,
                onSelected: (v) => setState(() {
                  if (v) {
                    _selectedAmenityIds.add(a.id);
                  } else {
                    _selectedAmenityIds.remove(a.id);
                  }
                }),
              );
            }).toList(),
          ),
          loading: () => const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
          error: (error, _) => Text(friendlyErrorMessage(error, 'Could not load amenities.')),
        ),
      ],
    );
  }
}
