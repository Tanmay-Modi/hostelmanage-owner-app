import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../core/theme/app_theme.dart';

class BankSettingsScreen extends ConsumerStatefulWidget {
  const BankSettingsScreen({super.key});

  @override
  ConsumerState<BankSettingsScreen> createState() => _BankSettingsScreenState();
}

class _BankSettingsScreenState extends ConsumerState<BankSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _holderName = TextEditingController();
  final _accountNumber = TextEditingController();
  final _ifsc = TextEditingController();
  final _bankName = TextEditingController();
  final _branch = TextEditingController();
  bool _saving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _holderName.dispose();
    _accountNumber.dispose();
    _ifsc.dispose();
    _bankName.dispose();
    _branch.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).updateBank(
            bankAccountHolderName: _holderName.text.trim().isEmpty ? null : _holderName.text.trim(),
            bankAccountNumber: _accountNumber.text.trim().isEmpty ? null : _accountNumber.text.trim(),
            bankIfsc: _ifsc.text.trim().isEmpty ? null : _ifsc.text.trim(),
            bankName: _bankName.text.trim().isEmpty ? null : _bankName.text.trim(),
            bankBranch: _branch.text.trim().isEmpty ? null : _branch.text.trim(),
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
      appBar: AppBar(title: const Text('Bank Details')),
      body: settingsAsync.when(
        data: (settings) {
          if (!_initialized) {
            _holderName.text = settings.bankAccountHolderName ?? '';
            _accountNumber.text = settings.bankAccountNumber ?? '';
            _ifsc.text = settings.bankIfsc ?? '';
            _bankName.text = settings.bankName ?? '';
            _branch.text = settings.bankBranch ?? '';
            _initialized = true;
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Used for payouts, and shown to tenants when Bank Transfer is enabled as a payment method.',
                  style: TextStyle(color: context.colors.textSecondary),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _holderName,
                  decoration: const InputDecoration(labelText: 'Account holder name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _accountNumber,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Account number'),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return null;
                    return RegExp(r'^[0-9]{9,18}$').hasMatch(value) ? null : 'Account number must be 9-18 digits';
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ifsc,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'IFSC code', hintText: 'e.g. HDFC0001234'),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return null;
                    return RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(value.toUpperCase()) ? null : 'Enter a valid 11-character IFSC code';
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bankName,
                  decoration: const InputDecoration(labelText: 'Bank name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _branch,
                  decoration: const InputDecoration(labelText: 'Branch'),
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
