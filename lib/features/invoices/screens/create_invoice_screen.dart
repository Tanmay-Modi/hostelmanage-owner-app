import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/l10n/l10n.dart';

class CreateInvoiceScreen extends ConsumerStatefulWidget {
  const CreateInvoiceScreen({super.key, required this.bookingId, required this.tenantName, this.suggestedAmount});

  final String bookingId;
  final String tenantName;
  final double? suggestedAmount;

  @override
  ConsumerState<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends ConsumerState<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(text: widget.suggestedAmount?.toStringAsFixed(0) ?? '');
  final _dueDate = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
  final _billingPeriod = TextEditingController(
    text: '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}',
  );
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _dueDate.dispose();
    _billingPeriod.dispose();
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
    final providers = context.providers;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await ref.read(invoiceRepositoryProvider).create(
            bookingId: widget.bookingId,
            amount: double.parse(_amount.text.trim()),
            dueDate: _dueDate.text.trim(),
            billingPeriod: _billingPeriod.text.trim(),
          );
      providers.invalidate(invoicesProvider);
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
      appBar: AppBar(title: Text(tr('Create Invoice'))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(tr('Tenant: {0}', [widget.tenantName]), style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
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
              controller: _dueDate,
              readOnly: true,
              decoration: InputDecoration(labelText: tr('Due date')),
              onTap: _pickDueDate,
              validator: (v) => (v ?? '').isEmpty ? tr('Required') : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _billingPeriod,
              decoration: InputDecoration(labelText: tr('Billing period (YYYY-MM)')),
              validator: (v) => RegExp(r'^\d{4}-\d{2}$').hasMatch(v ?? '') ? null : tr('Format: YYYY-MM'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(tr('Create Invoice')),
            ),
          ],
        ),
      ),
    );
  }
}
