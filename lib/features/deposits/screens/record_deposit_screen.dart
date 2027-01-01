import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/utils/error_message.dart';
import '../../../core/l10n/l10n.dart';

Map<String, String> get _paymentMethods => {
  'cash': tr('Cash'),
  'bank_transfer': tr('Bank Transfer'),
  'upi': tr('UPI'),
  'cheque': tr('Cheque'),
  'online': tr('Online Payment'),
  'net_banking': tr('Net Banking'),
  'card': tr('Card'),
  'wallet': tr('Wallet'),
};

class RecordDepositScreen extends ConsumerStatefulWidget {
  const RecordDepositScreen({super.key});

  @override
  ConsumerState<RecordDepositScreen> createState() => _RecordDepositScreenState();
}

class _RecordDepositScreenState extends ConsumerState<RecordDepositScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _collectedOn = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  final _transactionId = TextEditingController();
  Tenant? _selectedTenant;
  String _paymentMethod = 'cash';
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _collectedOn.dispose();
    _transactionId.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));
    if (picked != null) _collectedOn.text = picked.toIso8601String().split('T').first;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedTenant == null) return;

    setState(() => _saving = true);
    try {
      await ref.read(depositRepositoryProvider).create(
            tenantId: _selectedTenant!.id,
            amount: double.parse(_amount.text.trim()),
            paymentMethod: _paymentMethod,
            collectedOn: _collectedOn.text.trim(),
            transactionId: _transactionId.text.trim().isEmpty ? null : _transactionId.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tenantsAsync = ref.watch(tenantsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Record Deposit'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            tenantsAsync.when(
              data: (tenants) => DropdownButtonFormField<Tenant>(
                initialValue: _selectedTenant,
                decoration: InputDecoration(labelText: tr('Tenant')),
                items: tenants.where((t) => t.hasBooking).map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                onChanged: (t) => setState(() => _selectedTenant = t),
                validator: (v) => v == null ? tr('Select a tenant') : null,
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text(friendlyErrorMessage(e, tr('Could not load tenants.'))),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: tr('Amount (₹)')),
              validator: (v) {
                final value = double.tryParse(v ?? '');
                return (value == null || value <= 0) ? tr('Enter a valid amount') : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _collectedOn,
              readOnly: true,
              decoration: InputDecoration(labelText: tr('Collected on')),
              onTap: _pickDate,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              decoration: InputDecoration(labelText: tr('Payment method')),
              items: _paymentMethods.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) => setState(() => _paymentMethod = v ?? _paymentMethod),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _transactionId,
              decoration: InputDecoration(labelText: tr('Transaction ID (optional)')),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(tr('Record Deposit')),
            ),
          ],
        ),
      ),
    );
  }
}
