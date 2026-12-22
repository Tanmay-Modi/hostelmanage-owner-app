import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/utils/error_message.dart';

class WhatsappSettingsScreen extends ConsumerStatefulWidget {
  const WhatsappSettingsScreen({super.key});

  @override
  ConsumerState<WhatsappSettingsScreen> createState() => _WhatsappSettingsScreenState();
}

class _WhatsappSettingsScreenState extends ConsumerState<WhatsappSettingsScreen> {
  bool _enabled = false;
  final _apiKey = TextEditingController();
  final _fromNumber = TextEditingController();
  bool _hadApiKey = false;
  bool _saving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _apiKey.dispose();
    _fromNumber.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_enabled) {
      if (!_hadApiKey && _apiKey.text.trim().isEmpty) {
        _error('API key is required to enable WhatsApp.');
        return;
      }
      if (_fromNumber.text.trim().isEmpty) {
        _error('Sender number is required to enable WhatsApp.');
        return;
      }
    }

    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).updateWhatsapp(
            enabled: _enabled,
            apiKey: _apiKey.text.trim().isEmpty ? null : _apiKey.text.trim(),
            fromNumber: _fromNumber.text.trim().isEmpty ? null : _fromNumber.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _error(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(hostelSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('WhatsApp')),
      body: settingsAsync.when(
        data: (settings) {
          if (!_initialized) {
            _enabled = settings.whatsappEnabled;
            _hadApiKey = settings.whatsappHasApiKey;
            _fromNumber.text = settings.whatsappFromNumber ?? '';
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Enable WhatsApp'),
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _apiKey,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'API key',
                  hintText: _hadApiKey ? 'Leave blank to keep existing' : null,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fromNumber,
                keyboardType: TextInputType.phone,
                // A sender can be an international number: "+" and at most 15 digits (E.164).
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')), LengthLimitingTextInputFormatter(16)],
                decoration: const InputDecoration(labelText: 'Sender number'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save Changes'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load settings.'))),
      ),
    );
  }
}
