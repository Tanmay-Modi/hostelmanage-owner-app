import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/utils/error_message.dart';

class RazorpaySettingsScreen extends ConsumerStatefulWidget {
  const RazorpaySettingsScreen({super.key});

  @override
  ConsumerState<RazorpaySettingsScreen> createState() => _RazorpaySettingsScreenState();
}

class _RazorpaySettingsScreenState extends ConsumerState<RazorpaySettingsScreen> {
  bool _enabled = false;
  final _keyId = TextEditingController();
  final _keySecret = TextEditingController();
  bool _saving = false;
  bool _initialized = false;
  bool _hadSecret = false;

  @override
  void dispose() {
    _keyId.dispose();
    _keySecret.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_enabled && _keyId.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Key ID is required to enable Razorpay.')));
      return;
    }
    if (_enabled && !_hadSecret && _keySecret.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Key Secret is required to enable Razorpay.')));
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).updateRazorpay(
            enabled: _enabled,
            keyId: _keyId.text.trim().isEmpty ? null : _keyId.text.trim(),
            keySecret: _keySecret.text.trim().isEmpty ? null : _keySecret.text.trim(),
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

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(hostelSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Razorpay')),
      body: settingsAsync.when(
        data: (settings) {
          if (!_initialized) {
            _enabled = settings.razorpayEnabled;
            _keyId.text = settings.razorpayKeyId ?? '';
            _hadSecret = settings.razorpayHasSecret;
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Enable Razorpay'),
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _keyId,
                decoration: const InputDecoration(labelText: 'Key ID'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _keySecret,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Key Secret',
                  hintText: _hadSecret ? 'Leave blank to keep existing' : null,
                ),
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
