import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/ui/ui.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/utils/error_message.dart';
import '../../../core/l10n/l10n.dart';

Map<String, String> get _methodLabels => {
  'upi': tr('UPI'),
  'bank_transfer': tr('Bank Transfer'),
  'net_banking': tr('Net Banking'),
  'card': tr('Card'),
  'wallet': tr('Wallet'),
};

class PaymentMethodsSettingsScreen extends ConsumerStatefulWidget {
  const PaymentMethodsSettingsScreen({super.key});

  @override
  ConsumerState<PaymentMethodsSettingsScreen> createState() => _PaymentMethodsSettingsScreenState();
}

class _PaymentMethodsSettingsScreenState extends ConsumerState<PaymentMethodsSettingsScreen> {
  Map<String, bool> _methods = {};
  final _upiId = TextEditingController();
  bool _saving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _upiId.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final propertyId = await ref.read(myFirstPropertyIdProvider.future);
    if (propertyId == null) return;

    setState(() => _saving = true);
    try {
      await ref.read(propertyRepositoryProvider).updatePaymentMethods(
            propertyId,
            _methods,
            upiId: _upiId.text.trim(),
          );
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

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(hostelSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Payment Methods'))),
      body: settingsAsync.when(
        data: (settings) {
          if (!_initialized) {
            _methods = Map.of(settings.paymentMethods)..remove('cash');
            _upiId.text = settings.upiId ?? '';
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                tr('Choose which payment options tenants see on the booking-payment screen. Cash is always available.'),
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: Text(tr('Cash')),
                value: true,
                onChanged: null,
              ),
              for (final entry in _methodLabels.entries)
                SwitchListTile(
                  title: Text(entry.value),
                  value: _methods[entry.key] ?? false,
                  onChanged: (v) => setState(() => _methods[entry.key] = v),
                ),
              if (_methods['upi'] == true) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _upiId,
                  decoration: InputDecoration(labelText: tr('UPI ID'), hintText: 'e.g. owner@okhdfcbank'),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(tr('Save Changes')),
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
