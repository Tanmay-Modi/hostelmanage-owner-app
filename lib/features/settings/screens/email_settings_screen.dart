import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/ui/ui.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/utils/error_message.dart';
import '../../../core/l10n/l10n.dart';

enum _Channel { none, smtp2go, smtp }

class EmailSettingsScreen extends ConsumerStatefulWidget {
  const EmailSettingsScreen({super.key});

  @override
  ConsumerState<EmailSettingsScreen> createState() => _EmailSettingsScreenState();
}

class _EmailSettingsScreenState extends ConsumerState<EmailSettingsScreen> {
  _Channel _channel = _Channel.none;
  bool _initialized = false;
  bool _saving = false;
  bool _sendingTest = false;

  // SMTP2GO
  final _smtp2goFrom = TextEditingController();
  final _smtp2goApiKey = TextEditingController();
  bool _smtp2goHadApiKey = false;

  // Custom SMTP
  final _smtpHost = TextEditingController();
  final _smtpPort = TextEditingController();
  final _smtpUsername = TextEditingController();
  final _smtpPassword = TextEditingController();
  final _smtpFrom = TextEditingController();
  String _smtpEncryption = 'tls';
  bool _smtpHadPassword = false;

  final _testEmail = TextEditingController();

  @override
  void dispose() {
    _smtp2goFrom.dispose();
    _smtp2goApiKey.dispose();
    _smtpHost.dispose();
    _smtpPort.dispose();
    _smtpUsername.dispose();
    _smtpPassword.dispose();
    _smtpFrom.dispose();
    _testEmail.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      if (_channel == _Channel.smtp2go) {
        if (_smtp2goFrom.text.trim().isEmpty) {
          _error(tr('A valid From address is required to enable SMTP2GO.'));
          return;
        }
        await ref.read(settingsRepositoryProvider).updateSmtp2Go(
              enabled: true,
              fromAddress: _smtp2goFrom.text.trim(),
              apiKey: _smtp2goApiKey.text.trim().isEmpty ? null : _smtp2goApiKey.text.trim(),
            );
      } else if (_channel == _Channel.smtp) {
        if (_smtpHost.text.trim().isEmpty || _smtpFrom.text.trim().isEmpty) {
          _error(tr('SMTP host and From address are required to enable custom SMTP.'));
          return;
        }
        await ref.read(settingsRepositoryProvider).updateSmtp(
              enabled: true,
              host: _smtpHost.text.trim(),
              port: int.tryParse(_smtpPort.text.trim()),
              username: _smtpUsername.text.trim(),
              password: _smtpPassword.text.trim().isEmpty ? null : _smtpPassword.text.trim(),
              encryption: _smtpEncryption,
              fromAddress: _smtpFrom.text.trim(),
            );
      } else {
        // Turn both off.
        await ref.read(settingsRepositoryProvider).updateSmtp2Go(enabled: false);
        await ref.read(settingsRepositoryProvider).updateSmtp(enabled: false);
      }

      if (!mounted) return;
      ref.invalidate(hostelSettingsProvider);
      showToast(context, tr('Saved'));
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

  Future<void> _sendTestEmail() async {
    if (_testEmail.text.trim().isEmpty) return;

    setState(() => _sendingTest = true);
    try {
      await ref.read(settingsRepositoryProvider).sendTestEmail(_testEmail.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Test email sent to {0}.', [_testEmail.text.trim()]))));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _sendingTest = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(hostelSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Email (SMTP)'))),
      body: settingsAsync.when(
        data: (settings) {
          if (!_initialized) {
            _channel = settings.smtp2goEnabled
                ? _Channel.smtp2go
                : settings.smtpEnabled
                    ? _Channel.smtp
                    : _Channel.none;
            _smtp2goFrom.text = settings.smtp2goFromAddress ?? '';
            _smtp2goHadApiKey = settings.smtp2goHasApiKey;
            _smtpHost.text = settings.smtpHost ?? '';
            _smtpPort.text = settings.smtpPort?.toString() ?? '';
            _smtpUsername.text = settings.smtpUsername ?? '';
            _smtpFrom.text = settings.smtpFromAddress ?? '';
            _smtpEncryption = settings.smtpEncryption ?? 'tls';
            _smtpHadPassword = settings.smtpHasPassword;
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                tr('Only one email channel can be active at a time.'),
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              RadioListTile<_Channel>(
                title: Text(tr('Off')),
                value: _Channel.none,
                groupValue: _channel,
                onChanged: (v) => setState(() => _channel = v!),
              ),
              RadioListTile<_Channel>(
                title: Text(tr('SMTP2GO (API key)')),
                value: _Channel.smtp2go,
                groupValue: _channel,
                onChanged: (v) => setState(() => _channel = v!),
              ),
              if (_channel == _Channel.smtp2go) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _smtp2goFrom,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(labelText: tr('From address')),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _smtp2goApiKey,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: tr('API key'),
                          hintText: _smtp2goHadApiKey ? tr('Leave blank to keep existing') : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
              RadioListTile<_Channel>(
                title: Text(tr('Custom SMTP')),
                value: _Channel.smtp,
                groupValue: _channel,
                onChanged: (v) => setState(() => _channel = v!),
              ),
              if (_channel == _Channel.smtp) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _smtpHost,
                        decoration: InputDecoration(labelText: tr('SMTP host')),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _smtpPort,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: tr('Port')),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _smtpEncryption,
                        decoration: InputDecoration(labelText: tr('Encryption')),
                        items: [
                          DropdownMenuItem(value: 'tls', child: Text(tr('TLS (STARTTLS)'))),
                          DropdownMenuItem(value: 'ssl', child: Text(tr('SSL'))),
                          DropdownMenuItem(value: 'none', child: Text(tr('None'))),
                        ],
                        onChanged: (v) => setState(() => _smtpEncryption = v ?? 'tls'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _smtpUsername,
                        decoration: InputDecoration(labelText: tr('Username')),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _smtpPassword,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: tr('Password'),
                          hintText: _smtpHadPassword ? tr('Leave blank to keep existing') : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _smtpFrom,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(labelText: tr('From address')),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(tr('Save Changes')),
              ),
              const Divider(height: 40),
              Text(tr('Test email connection'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _testEmail,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: tr('Send a test email to')),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _sendingTest ? null : _sendTestEmail,
                child: _sendingTest
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(tr('Send Test Email')),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, tr('Could not load settings.')))),
      ),
    );
  }
}
