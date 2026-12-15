import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_toast.dart';

class GstSettingsScreen extends ConsumerStatefulWidget {
  const GstSettingsScreen({super.key});

  @override
  ConsumerState<GstSettingsScreen> createState() => _GstSettingsScreenState();
}

class _GstSettingsScreenState extends ConsumerState<GstSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _gstin = TextEditingController();
  final _legalName = TextEditingController();
  final _address = TextEditingController();
  bool _saving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _gstin.dispose();
    _legalName.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).updateGst(
            gstin: _gstin.text.trim().isEmpty ? null : _gstin.text.trim(),
            gstLegalName: _legalName.text.trim().isEmpty ? null : _legalName.text.trim(),
            gstAddress: _address.text.trim().isEmpty ? null : _address.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(hostelSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('GST Details')),
      body: settingsAsync.when(
        data: (settings) {
          if (!_initialized) {
            _gstin.text = settings.gstin ?? '';
            _legalName.text = settings.gstLegalName ?? '';
            _address.text = settings.gstAddress ?? '';
            _initialized = true;
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _gstin,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'GSTIN', hintText: 'e.g. 24ABCDE1234F1Z5'),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return null;
                    final valid = RegExp(r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$').hasMatch(value.toUpperCase());
                    return valid ? null : 'Enter a valid 15-character GSTIN';
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _legalName,
                  decoration: const InputDecoration(labelText: 'Legal / business name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _address,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Registered address'),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Save Changes'),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load settings.'))),
      ),
    );
  }
}
