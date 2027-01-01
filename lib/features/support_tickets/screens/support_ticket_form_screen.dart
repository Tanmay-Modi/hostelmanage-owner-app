import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../core/l10n/l10n.dart';

Map<String, String> get supportTicketPriorities => {'low': tr('Low'), 'medium': tr('Medium'), 'high': tr('High')};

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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppFormScaffold(
      title: tr('Raise Support Ticket'),
      saveLabel: tr('Submit'),
      isSaving: _saving,
      onSave: _save,
      children: [
        TextField(controller: _titleController, decoration: InputDecoration(labelText: tr('Title'))),
        formFieldGap,
        TextField(controller: _descController, maxLines: 4, decoration: InputDecoration(labelText: tr('Description'))),
        formFieldGap,
        DropdownButtonFormField<String>(
          initialValue: _priority,
          decoration: InputDecoration(labelText: tr('Priority')),
          items: supportTicketPriorities.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => _priority = v ?? _priority),
        ),
      ],
    );
  }
}
