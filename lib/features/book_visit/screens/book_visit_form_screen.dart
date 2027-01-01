import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../core/l10n/l10n.dart';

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
  String? _phoneError;

  Future<void> _save() async {
    if (_saving) return;
    final phoneError = IndianPhone.validate(_phoneController.text);
    setState(() => _phoneError = phoneError);
    if (phoneError != null) return;
    setState(() => _saving = true);
    // Read everything from `ref` before the first await: the screen can be
    // popped while a request is in flight, and `ref` is unusable after that.
    final repo = ref.read(visitBookingRepositoryProvider);
    final propertyIdFuture = ref.read(myFirstPropertyIdProvider.future);
    try {
      final propertyId = await propertyIdFuture;
      if (propertyId == null || !mounted) return;
      await repo.create(
            propertyId: propertyId,
            visitorName: _nameController.text.trim(),
            mobileNumber: IndianPhone.e164(_phoneController.text)!,
            visitDate: _dateController.text.trim(),
            visitTime: _timeController.text.trim(),
          );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      showToast(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppFormScaffold(
      title: tr('Schedule Visit'),
      saveLabel: tr('Schedule'),
      isSaving: _saving,
      onSave: _save,
      children: [
        TextField(controller: _nameController, decoration: InputDecoration(labelText: tr('Visitor name'))),
        formFieldGap,
        HmPhoneField(
          controller: _phoneController,
          errorText: _phoneError,
          onChanged: (_) => _phoneError == null ? null : setState(() => _phoneError = null),
        ),
        formFieldGap,
        TextField(
          controller: _dateController,
          readOnly: true,
          decoration: InputDecoration(labelText: tr('Visit date')),
          onTap: () async {
            final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2100));
            if (picked != null) _dateController.text = picked.toIso8601String().split('T').first;
          },
        ),
        formFieldGap,
        TextField(controller: _timeController, decoration: InputDecoration(labelText: tr('Visit time (HH:mm)'))),
      ],
    );
  }
}
