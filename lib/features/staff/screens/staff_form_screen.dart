import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/widgets/app_toast.dart';

class StaffFormScreen extends ConsumerStatefulWidget {
  const StaffFormScreen({super.key});

  @override
  ConsumerState<StaffFormScreen> createState() => _StaffFormScreenState();
}

class _StaffFormScreenState extends ConsumerState<StaffFormScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _role = TextEditingController();
  final _salary = TextEditingController();
  final _phone = TextEditingController();
  final _joinedOn = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null) return;
      await ref.read(staffRepositoryProvider).create(
            propertyId: propertyId,
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            role: _role.text.trim(),
            monthlySalary: double.tryParse(_salary.text) ?? 0,
            joinedOn: _joinedOn.text.trim(),
            phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
          );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppFormScaffold(
      title: 'Add Staff Member',
      isSaving: _saving,
      onSave: _save,
      children: [
        TextField(controller: _firstName, decoration: const InputDecoration(labelText: 'First name')),
        formFieldGap,
        TextField(controller: _lastName, decoration: const InputDecoration(labelText: 'Last name')),
        formFieldGap,
        TextField(controller: _role, decoration: const InputDecoration(labelText: 'Role (e.g. Caretaker)')),
        formFieldGap,
        TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone (optional)')),
        formFieldGap,
        TextField(controller: _salary, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Monthly salary (₹)')),
        formFieldGap,
        TextField(controller: _joinedOn, decoration: const InputDecoration(labelText: 'Joined on')),
      ],
    );
  }
}
