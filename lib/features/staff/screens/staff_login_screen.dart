import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/staff_providers.dart';
import '../../../shared/ui/hm_phone.dart';
import '../../../core/l10n/l10n.dart';

/// Phone-entry step of Staff-mode login — any signed-in Staff member
/// (caretaker/cook/security/etc.), not the hostel owner. See
/// [StaffSessionController].
class StaffLoginScreen extends ConsumerStatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  ConsumerState<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends ConsumerState<StaffLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String _toE164(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) return '+91$digits';
    if (digits.startsWith('91') && digits.length == 12) return '+$digits';
    return raw.startsWith('+') ? raw : '+$digits';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    final phone = _toE164(_phoneController.text.trim());

    try {
      await ref.read(staffAuthRepositoryProvider).requestOtp(phone);
      if (!mounted) return;
      Navigator.of(context).pushNamed(AppRoutes.staffOtpVerify, arguments: phone);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Staff Sign In'))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.qr_code_scanner, size: 56, color: Colors.indigo),
              const SizedBox(height: 16),
              Text(tr('Staff Sign In'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                tr('Sign in with your registered staff mobile number to scan gate passes.'),
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.number,
                // Digits only, at most 10 (the same rule as every other
                // mobile field — see IndianPhone in hm_phone.dart).
                inputFormatters: IndianPhone.formatters,
                decoration: InputDecoration(labelText: tr('Mobile number'), hintText: '9876543210', prefixText: '+91 '),
                validator: (v) {
                  final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  if (digits.length != 10) return tr('Enter a valid 10-digit mobile number');
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(tr('Send OTP')),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(tr('Hostel owner? Sign in here')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
