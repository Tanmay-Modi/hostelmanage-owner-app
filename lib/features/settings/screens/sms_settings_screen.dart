import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/utils/error_message.dart';

class SmsSettingsScreen extends ConsumerStatefulWidget {
  const SmsSettingsScreen({super.key});

  @override
  ConsumerState<SmsSettingsScreen> createState() => _SmsSettingsScreenState();
}

class _SmsSettingsScreenState extends ConsumerState<SmsSettingsScreen> {
  bool _enabled = false;
  final _accountSid = TextEditingController();
  final _authToken = TextEditingController();
  final _fromNumber = TextEditingController();
  bool _hadAuthToken = false;
  bool _saving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _accountSid.dispose();
    _authToken.dispose();
    _fromNumber.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_enabled) {
      if (_accountSid.text.trim().isEmpty) {
        _error('Account SID is required to enable SMS.');
        return;
      }
      if (!_hadAuthToken && _authToken.text.trim().isEmpty) {
        _error('Auth token is required to enable SMS.');
        return;
      }
      if (_fromNumber.text.trim().isEmpty) {
        _error('Sender number is required to enable SMS.');
        return;
      }
    }

    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).updateSms(
            enabled: _enabled,
            accountSid: _accountSid.text.trim().isEmpty ? null : _accountSid.text.trim(),
            authToken: _authToken.text.trim().isEmpty ? null : _authToken.text.trim(),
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
      appBar: AppBar(title: const Text('SMS')),
      body: settingsAsync.when(
        data: (settings) {
          if (!_initialized) {
            _enabled = settings.smsEnabled;
            _accountSid.text = settings.smsAccountSid ?? '';
            _hadAuthToken = settings.smsHasAuthToken;
            _fromNumber.text = settings.smsFromNumber ?? '';
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Enable SMS'),
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _accountSid,
                decoration: const InputDecoration(labelText: 'Account SID'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _authToken,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Auth token',
                  hintText: _hadAuthToken ? 'Leave blank to keep existing' : null,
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
