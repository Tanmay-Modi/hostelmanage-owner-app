import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../core/repositories/otp_auth_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_form_scaffold.dart';
import '../../../shared/widgets/auth_hero_header.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _hostelName = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();

  List<HostelCategoryOption> _categories = const [];
  HostelCategoryOption? _selectedCategory;
  bool _loadingCategories = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await ref.read(otpAuthRepositoryProvider).fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _selectedCategory = categories.isNotEmpty ? categories.first : null;
        _loadingCategories = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadingCategories = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    }
  }

  String _toE164(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 10) return '+91$digits';
    if (digits.startsWith('91') && digits.length == 12) return '+$digits';
    return raw.startsWith('+') ? raw : '+$digits';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) return;

    setState(() => _saving = true);
    final phone = _toE164(_phone.text.trim());

    try {
      await ref.read(otpAuthRepositoryProvider).register(
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            email: _email.text.trim(),
            phone: phone,
            hostelName: _hostelName.text.trim(),
            categoryId: _selectedCategory!.id,
            address: _address.text.trim(),
            city: _city.text.trim(),
            state: _state.text.trim(),
            pincode: _pincode.text.trim(),
          );

      await ref.read(otpAuthRepositoryProvider).requestOtp(phone);
      if (!mounted) return;
      Navigator.of(context).pushNamed(AppRoutes.otpVerify, arguments: {'phone': phone, 'channel': 'whatsapp'});
    } on ApiException catch (e) {
      if (!mounted) return;

      // Started this signup before (account+property already created) but
      // closed the app before finishing the OTP step — the account exists
      // but can still log in via OTP same as any other account, so resume
      // there instead of leaving them stuck on a dead-end "already exists"
      // error with no password to fall back on.
      if (e.code == 'ACCOUNT_PENDING_VERIFICATION') {
        try {
          await ref.read(otpAuthRepositoryProvider).requestOtp(phone);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
          Navigator.of(context).pushNamed(AppRoutes.otpVerify, arguments: {'phone': phone, 'channel': 'whatsapp'});
        } on ApiException catch (resendError) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resendError.displayMessage)));
        }
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AuthHeroHeader(title: 'Register Your Hostel', compact: true, showBack: true),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(AppRadius.xl), topRight: Radius.circular(AppRadius.xl)),
                ),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "We'll send a verification code to your mobile number — no password needed.",
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const FormSectionLabel('Your Details'),
              TextFormField(
                controller: _firstName,
                decoration: const InputDecoration(labelText: 'First name'),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              ),
              formFieldGap,
              TextFormField(
                controller: _lastName,
                decoration: const InputDecoration(labelText: 'Last name'),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              ),
              formFieldGap,
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email address'),
                validator: (v) => (v ?? '').contains('@') ? null : 'Enter a valid email',
              ),
              formFieldGap,
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile number', hintText: '9876543210'),
                validator: (v) {
                  final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  return digits.length < 10 ? 'Enter a valid mobile number' : null;
                },
              ),
              const FormSectionLabel('Your Hostel'),
              TextFormField(
                controller: _hostelName,
                decoration: const InputDecoration(labelText: 'Hostel name'),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              ),
              formFieldGap,
              _loadingCategories
                  ? const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                  : DropdownButtonFormField<HostelCategoryOption>(
                      initialValue: _selectedCategory,
                      decoration: const InputDecoration(labelText: 'Hostel type'),
                      items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
                      onChanged: (v) => setState(() => _selectedCategory = v),
                    ),
              formFieldGap,
              TextFormField(
                controller: _address,
                decoration: const InputDecoration(labelText: 'Address'),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              ),
              formFieldGap,
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _city,
                      decoration: const InputDecoration(labelText: 'City'),
                      validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextFormField(
                      controller: _state,
                      decoration: const InputDecoration(labelText: 'State'),
                      validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
                          formFieldGap,
                          TextFormField(
                            controller: _pincode,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Pincode'),
                            validator: (v) => (v ?? '').trim().length < 4 ? 'Enter a valid pincode' : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.all(AppSpacing.md),
          child: ElevatedButton(
            onPressed: (_saving || _loadingCategories) ? null : _submit,
            child: _saving
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                : const Text('Create Account'),
          ),
        ),
      ),
    );
  }
}
