import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';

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
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await ref.read(invoiceRepositoryProvider).create(
            bookingId: widget.bookingId,
            amount: double.parse(_amount.text.trim()),
            dueDate: _dueDate.text.trim(),
            billingPeriod: _billingPeriod.text.trim(),
          );
      ref.invalidate(invoicesProvider);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Invoice')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Tenant: ${widget.tenantName}', style: TextStyle(color: context.colors.textSecondary)),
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
              validator: (v) => RegExp(r'^\d{4}-\d{2}$').hasMatch(v ?? '') ? null : 'Format: YYYY-MM',
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Create Invoice'),
            ),
          ],
        ),
      ),
    );
  }
}
