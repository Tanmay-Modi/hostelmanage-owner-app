import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/hostel_rule.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/widgets/app_toast.dart';

class HostelRuleFormScreen extends ConsumerStatefulWidget {
  const HostelRuleFormScreen({super.key, this.rule});

  final HostelRule? rule;

  @override
  ConsumerState<HostelRuleFormScreen> createState() => _HostelRuleFormScreenState();
}

class _HostelRuleFormScreenState extends ConsumerState<HostelRuleFormScreen> {
  late final _titleController = TextEditingController(text: widget.rule?.title);
  late final _descController = TextEditingController(text: widget.rule?.description);
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      if (widget.rule == null) {
        final propertyId = await ref.read(myFirstPropertyIdProvider.future);
        if (propertyId == null) return;
        await ref.read(hostelRuleRepositoryProvider).create(propertyId, _titleController.text.trim(), _descController.text.trim());
      } else {
        await ref.read(hostelRuleRepositoryProvider).update(widget.rule!.id, _titleController.text.trim(), _descController.text.trim());
      }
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
      title: widget.rule == null ? 'Add Rule' : 'Edit Rule',
      isSaving: _saving,
      onSave: _save,
      children: [
        TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
        formFieldGap,
        TextField(controller: _descController, maxLines: 4, decoration: const InputDecoration(labelText: 'Description')),
      ],
    );
  }
}
