import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';

const _paymentMethods = {
  'cash': 'Cash',
  'bank_transfer': 'Bank Transfer',
  'upi': 'UPI',
  'cheque': 'Cheque',
  'online': 'Online Payment',
  'net_banking': 'Net Banking',
  'card': 'Card',
  'wallet': 'Wallet',
};

class RecordPaymentScreen extends ConsumerStatefulWidget {
  const RecordPaymentScreen({super.key, required this.bookingId, required this.tenantName, this.suggestedAmount});

  final String bookingId;
  final String tenantName;
  final double? suggestedAmount;

  @override
  ConsumerState<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends ConsumerState<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(text: widget.suggestedAmount?.toStringAsFixed(0) ?? '');
  final _dueDate = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  final _billingPeriod = TextEditingController(
    text: '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}',
  );
  final _transactionId = TextEditingController();
  final _notes = TextEditingController();
  String _paymentMethod = 'cash';
  bool _markPaidNow = true;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _dueDate.dispose();
    _billingPeriod.dispose();
    _transactionId.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _dueDate.text = picked.toIso8601String().split('T').first;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await ref.read(paymentRepositoryProvider).create(
            bookingId: widget.bookingId,
            amount: double.parse(_amount.text.trim()),
            dueDate: _dueDate.text.trim(),
            paymentMethod: _paymentMethod,
            billingPeriod: _billingPeriod.text.trim().isEmpty ? null : _billingPeriod.text.trim(),
            paidAt: _markPaidNow ? DateTime.now().toIso8601String().split('T').first : null,
            transactionId: _transactionId.text.trim().isEmpty ? null : _transactionId.text.trim(),
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          );
      ref.invalidate(paymentsProvider);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Record Payment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Tenant: ${widget.tenantName}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
              validator: (v) {
                final value = double.tryParse(v ?? '');
                return (value == null || value <= 0) ? 'Enter a valid amount' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dueDate,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Due date'),
              onTap: _pickDueDate,
              validator: (v) => (v ?? '').isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _billingPeriod,
              decoration: const InputDecoration(labelText: 'Billing period (YYYY-MM)'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              decoration: const InputDecoration(labelText: 'Payment method'),
              items: _paymentMethods.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
              onChanged: (v) => setState(() => _paymentMethod = v ?? _paymentMethod),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as paid today'),
              value: _markPaidNow,
              onChanged: (v) => setState(() => _markPaidNow = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _transactionId,
              decoration: const InputDecoration(labelText: 'Transaction ID (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Record Payment'),
            ),
          ],
        ),
      ),
    );
  }
}
