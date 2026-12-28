import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/staff_providers.dart';

class StaffOtpVerifyScreen extends ConsumerStatefulWidget {
  const StaffOtpVerifyScreen({super.key, required this.phone});

  final String phone;

  @override
  ConsumerState<StaffOtpVerifyScreen> createState() => _StaffOtpVerifyScreenState();
}

class _StaffOtpVerifyScreenState extends ConsumerState<StaffOtpVerifyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  bool _loading = false;
  bool _resending = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final (token, session) =
          await ref.read(staffAuthRepositoryProvider).verifyOtp(widget.phone, _otpController.text.trim());
      await ref.read(staffSessionControllerProvider.notifier).setAuthenticated(token, session);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.staffHome, (route) => false);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      await ref.read(staffAuthRepositoryProvider).requestOtp(widget.phone);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP resent.')));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify your number')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Enter the 6-digit code sent to', style: TextStyle(color: Colors.grey[700])),
              const SizedBox(height: 2),
              Text(widget.phone, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 24),
              TextFormField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 8),
                decoration: const InputDecoration(labelText: 'OTP code', counterText: ''),
                validator: (value) => (value ?? '').trim().length < 4 ? 'Enter the OTP code' : null,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _verify,
                  child: _loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Verify & Continue'),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _resending ? null : _resend,
                  child: Text(_resending ? 'Resending...' : 'Resend OTP'),
                ),
              ),
              const SizedBox(height: 8),
              Text('No code? Ask your hostel owner to check your number and turn on staff app access for you.', style: TextStyle(color: Colors.grey[700])),
            ],
          ),
        ),
      ),
    );
  }
}
