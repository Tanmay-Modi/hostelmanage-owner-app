import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/app_form_scaffold.dart';

const noticeTypes = {'general': 'General', 'maintenance': 'Maintenance', 'emergency': 'Emergency', 'event': 'Event'};
const noticePriorities = {'low': 'Low', 'medium': 'Medium', 'high': 'High'};

class NoticeFormScreen extends ConsumerStatefulWidget {
  const NoticeFormScreen({super.key});

  @override
  ConsumerState<NoticeFormScreen> createState() => _NoticeFormScreenState();
}

class _NoticeFormScreenState extends ConsumerState<NoticeFormScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  String _type = 'general';
  String _priority = 'medium';
  bool _saving = false;
  bool _notifyWhatsapp = true;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null) return;
      final result = await ref.read(noticeRepositoryProvider).create(
            propertyId: propertyId,
            title: _titleController.text.trim(),
            content: _contentController.text.trim(),
            type: _type,
            priority: _priority,
            notifyWhatsapp: _notifyWhatsapp,
          );
      final wa = result['whatsapp'] as Map<String, dynamic>?;
      final queued = wa?['queued'] as int? ?? 0;
      if (mounted && _notifyWhatsapp && queued > 0) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('WhatsApp sent to $queued tenants')));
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
      title: 'Post Notice',
      saveLabel: 'Post',
      isSaving: _saving,
      onSave: _save,
      children: [
        TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
        formFieldGap,
        TextField(controller: _contentController, maxLines: 4, decoration: const InputDecoration(labelText: 'Content')),
        formFieldGap,
        DropdownButtonFormField<String>(
          initialValue: _type,
          decoration: const InputDecoration(labelText: 'Type'),
          items: noticeTypes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => _type = v ?? _type),
        ),
        formFieldGap,
        DropdownButtonFormField<String>(
          initialValue: _priority,
          decoration: const InputDecoration(labelText: 'Priority'),
          items: noticePriorities.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => _priority = v ?? _priority),
        ),
        formFieldGap,
        SwitchListTile(
          value: _notifyWhatsapp,
          onChanged: (v) => setState(() => _notifyWhatsapp = v),
          title: const Text('Notify via WhatsApp'),
          subtitle: const Text('Send this notice to all active tenants'),
          secondary: const Icon(Icons.chat, color: Color(0xFF25D366)),
        ),
      ],
    );
  }
}
