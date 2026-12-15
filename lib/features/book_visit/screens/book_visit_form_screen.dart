import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/widgets/app_toast.dart';

class BookVisitFormScreen extends ConsumerStatefulWidget {
  const BookVisitFormScreen({super.key});

  @override
  ConsumerState<BookVisitFormScreen> createState() => _BookVisitFormScreenState();
}

class _BookVisitFormScreenState extends ConsumerState<BookVisitFormScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  final _timeController = TextEditingController(text: '10:00');
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null) return;
      await ref.read(visitBookingRepositoryProvider).create(
            propertyId: propertyId,
            visitorName: _nameController.text.trim(),
            mobileNumber: _phoneController.text.trim(),
            visitDate: _dateController.text.trim(),
            visitTime: _timeController.text.trim(),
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
      title: 'Schedule Visit',
      saveLabel: 'Schedule',
      isSaving: _saving,
      onSave: _save,
      children: [
        TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Visitor name')),
        formFieldGap,
        TextField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile number')),
        formFieldGap,
        TextField(
          controller: _dateController,
          readOnly: true,
          decoration: const InputDecoration(labelText: 'Visit date'),
          onTap: () async {
            final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2100));
            if (picked != null) _dateController.text = picked.toIso8601String().split('T').first;
          },
        ),
        formFieldGap,
        TextField(controller: _timeController, decoration: const InputDecoration(labelText: 'Visit time (HH:mm)')),
      ],
    );
  }
}
