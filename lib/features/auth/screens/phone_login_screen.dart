import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/auth_hero_header.dart';
import '../../../shared/widgets/app_toast.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  bool _loading = false;
  String _channel = 'whatsapp';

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
      await ref.read(otpAuthRepositoryProvider).requestOtp(phone, channel: _channel);
      if (!mounted) return;
      Navigator.of(context).pushNamed(AppRoutes.otpVerify, arguments: {'phone': phone, 'channel': _channel});
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _channelOption({required String value, required IconData icon, required String label, bool recommended = false}) {
    final selected = _channel == value;
    final colors = context.colors;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _channel = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? colors.primary.withValues(alpha: 0.08) : Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: selected ? colors.primary : colors.border, width: selected ? 1.5 : 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 17, color: selected ? colors.primaryDark : colors.textSecondary),
                  const SizedBox(width: 7),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? colors.primaryDark : colors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                recommended ? 'RECOMMENDED' : '',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: colors.success, letterSpacing: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.primary,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeroHeader(title: 'Welcome back', subtitle: 'Run every hostel from one console.'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(AppRadius.xl), topRight: Radius.circular(AppRadius.xl)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sign in', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: colors.textPrimary)),
                    const SizedBox(height: 4),
                    Text(
                      'Enter your registered mobile number to receive a one-time code.',
                      style: TextStyle(color: colors.textSecondary, fontSize: 13.5),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Mobile number',
                        hintText: '9876543210',
                        prefixIcon: Icon(LucideIcons.phone),
                      ),
                      validator: (value) {
                        final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                        if (digits.length < 10) return 'Enter a valid mobile number';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Receive code via', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.textPrimary)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _channelOption(value: 'whatsapp', icon: LucideIcons.message_circle, label: 'WhatsApp', recommended: true),
                        const SizedBox(width: 10),
                        _channelOption(value: 'sms', icon: LucideIcons.message_square, label: 'SMS'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Send OTP'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('New hostel owner? ', style: TextStyle(color: colors.textSecondary, fontSize: 13.5)),
                          TextButton(
                            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.register),
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                            child: const Text('Register your hostel', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pushNamed(AppRoutes.staffLogin),
                        style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                        child: Text('Staff? Sign in here', style: TextStyle(color: colors.textSecondary, fontSize: 13.5)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
