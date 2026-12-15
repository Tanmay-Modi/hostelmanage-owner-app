import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/widgets/app_toast.dart';

const supportTicketPriorities = {'low': 'Low', 'medium': 'Medium', 'high': 'High'};

class SupportTicketFormScreen extends ConsumerStatefulWidget {
  const SupportTicketFormScreen({super.key});

  @override
  ConsumerState<SupportTicketFormScreen> createState() => _SupportTicketFormScreenState();
}

class _SupportTicketFormScreenState extends ConsumerState<SupportTicketFormScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _priority = 'medium';
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(supportTicketRepositoryProvider).create(
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            priority: _priority,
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
      title: 'Raise Support Ticket',
      saveLabel: 'Submit',
      isSaving: _saving,
      onSave: _save,
      children: [
        TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
        formFieldGap,
        TextField(controller: _descController, maxLines: 4, decoration: const InputDecoration(labelText: 'Description')),
        formFieldGap,
        DropdownButtonFormField<String>(
          initialValue: _priority,
          decoration: const InputDecoration(labelText: 'Priority'),
          items: supportTicketPriorities.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => _priority = v ?? _priority),
        ),
      ],
    );
  }
}
