import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/staff.dart';
import '../../../shared/widgets/empty_state.dart';

class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final firstName = TextEditingController();
    final lastName = TextEditingController();
    final role = TextEditingController();
    final salary = TextEditingController();
    final phone = TextEditingController();
    final joinedOn = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Staff Member'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: firstName, decoration: const InputDecoration(labelText: 'First name')),
              const SizedBox(height: 8),
              TextField(controller: lastName, decoration: const InputDecoration(labelText: 'Last name')),
              const SizedBox(height: 8),
              TextField(controller: role, decoration: const InputDecoration(labelText: 'Role (e.g. Caretaker)')),
              const SizedBox(height: 8),
              TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone (optional)')),
              const SizedBox(height: 8),
              TextField(controller: salary, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Monthly salary (₹)')),
              const SizedBox(height: 8),
              TextField(controller: joinedOn, decoration: const InputDecoration(labelText: 'Joined on')),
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
                await ref.read(staffRepositoryProvider).create(
                      propertyId: propertyId,
                      firstName: firstName.text.trim(),
                      lastName: lastName.text.trim(),
                      role: role.text.trim(),
                      monthlySalary: double.tryParse(salary.text) ?? 0,
                      joinedOn: joinedOn.text.trim(),
                      phone: phone.text.trim().isEmpty ? null : phone.text.trim(),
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
    );

    if (created == true) ref.invalidate(staffProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffAsync = ref.watch(staffProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Staff')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(staffProvider.future),
        child: AsyncListView<Staff>(
          asyncValue: staffAsync,
          emptyIcon: Icons.badge_outlined,
          emptyMessage: 'No staff members yet. Tap + to add one.',
          itemBuilder: (context, staff) => ListTile(
            title: Text(staff.fullName),
            subtitle: Text('${staff.role}${staff.phone != null ? ' · ${staff.phone}' : ''}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () async {
                await ref.read(staffRepositoryProvider).delete(staff.id);
                ref.invalidate(staffProvider);
              },
            ),
          ),
        ),
      ),
    );
  }
}
