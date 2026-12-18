import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../core/repositories/otp_auth_repository.dart';
import '../../../shared/ui/ui.dart';

/// Prototype `SCREENS.register` (multi-step). The backend's registration
/// endpoint takes owner + hostel details only, so the flow has two steps;
/// the prototype's third "Rooms & pricing" step has no API yet (see report).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  static const _steps = ['Owner details', 'Hostel details'];

  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _hostelName = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  final _scroll = ScrollController();

  List<HostelCategoryOption> _categories = const [];
  HostelCategoryOption? _selectedCategory;
  bool _loadingCategories = true;
  bool _saving = false;
  int _step = 1;
  String? _err;
  final Set<String> _bad = {};

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _email, _phone, _hostelName, _address, _city, _state, _pincode]) {
      c.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() => _loadingCategories = true);
    try {
      final categories = await ref.read(otpAuthRepositoryProvider).fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _selectedCategory = categories.isNotEmpty ? categories.first : null;
        _loadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingCategories = false);
      showToast(context, friendlyError(e), kind: ToastKind.error);
    }
  }


  bool _validate() {
    _bad.clear();
    String? err;
    void need(String key, bool ok, String msg) {
      if (!ok) {
        _bad.add(key);
        err ??= msg;
      }
    }

    if (_step == 1) {
      need('first', _firstName.text.trim().isNotEmpty, 'Please enter your first name');
      need('last', _lastName.text.trim().isNotEmpty, 'Please enter your last name');
      final phoneErr = IndianPhone.validate(_phone.text);
      need('phone', phoneErr == null, phoneErr ?? '');
      need('email', _email.text.contains('@'), 'Enter a valid email');
    } else {
      need('hostel', _hostelName.text.trim().isNotEmpty, 'Please enter your hostel name');
      need('type', _selectedCategory != null, 'Choose a hostel type');
      need('city', _city.text.trim().isNotEmpty, 'Please enter the city');
      need('state', _state.text.trim().isNotEmpty, 'Please enter the state');
      need('pincode', _pincode.text.trim().length >= 4, 'Enter a valid pincode');
      need('address', _address.text.trim().isNotEmpty, 'Please enter the full address');
    }
    setState(() => _err = err);
    return err == null;
  }

  void _next() {
    if (!_validate()) return;
    if (_step < _steps.length) {
      setState(() => _step++);
      if (_scroll.hasClients) _scroll.jumpTo(0);
      return;
    }
    _submit();
  }

  Future<void> _submit() async {
    if (_selectedCategory == null) return;
    setState(() => _saving = true);
    final phone = IndianPhone.e164(_phone.text)!;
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
      showToast(context, 'Hostel created · verify your number to continue');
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
          showToast(context, e.displayMessage, kind: ToastKind.info);
          Navigator.of(context).pushNamed(AppRoutes.otpVerify, arguments: {'phone': phone, 'channel': 'whatsapp'});
        } on ApiException catch (resendError) {
          if (!mounted) return;
          showToast(context, resendError.displayMessage, kind: ToastKind.error);
        }
        return;
      }
      showToast(context, e.displayMessage, kind: ToastKind.error);
    } catch (e) {
      if (mounted) showToast(context, friendlyError(e), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _clear(String k) {
    if (_bad.remove(k)) setState(() => _err = _bad.isEmpty ? null : _err);
  }

  @override
  Widget build(BuildContext context) {
    final last = _step == _steps.length;
    return HmScreen(
      title: 'Register hostel',
      subtitle: Text('Step $_step of ${_steps.length} · ${_steps[_step - 1]}'),
      controller: _scroll,
      onBack: _step > 1 ? () => setState(() => _step--) : null,
      sticky: BtnRow(flex: _step > 1 ? const [1, 2] : null, children: [
        if (_step > 1) HmButton(label: 'Back', kind: BtnKind.ghost, onTap: () => setState(() => _step--)),
        HmButton(label: last ? 'Create hostel' : 'Continue', loading: _saving, loadingLabel: 'Creating…', onTap: _next),
      ]),
      children: [
        HmStepperBar(total: _steps.length, current: _step),
        if (_step == 1) ..._ownerStep(context) else ..._hostelStep(context),
        if (_err != null) Padding(padding: const EdgeInsets.only(top: 6), child: FieldError(_err!)),
      ],
    );
  }

  List<Widget> _ownerStep(BuildContext context) => [
        FormSection(label: 'About you', children: [
          FieldGrid(
            left: HmField(label: 'First name', hint: 'e.g. Raj', controller: _firstName, error: _bad.contains('first'), textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('first')),
            right: HmField(label: 'Last name', hint: 'e.g. Patel', controller: _lastName, error: _bad.contains('last'), textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('last')),
          ),
          HmPhoneField(controller: _phone, error: _bad.contains('phone'), onChanged: (_) => _clear('phone')),
          HmField(label: 'Email', hint: 'you@example.com', controller: _email, keyboardType: TextInputType.emailAddress, error: _bad.contains('email'), onChanged: (_) => _clear('email')),
        ]),
      ];

  List<Widget> _hostelStep(BuildContext context) => [
        FormSection(label: 'Your hostel', children: [
          HmField(label: 'Hostel name', hint: 'e.g. Skyline Residency', controller: _hostelName, error: _bad.contains('hostel'), textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('hostel')),
        ]),
        FormSection(label: 'Hostel type', children: [
          if (_loadingCategories)
            const Skeleton(height: 38, radius: 999)
          else if (_categories.isEmpty)
            ErrorCard(what: 'hostel types', onRetry: _loadCategories)
          else if (_categories.length <= 4)
            HmSegmented<HostelCategoryOption>(
              options: [for (final c in _categories) (c, c.name)],
              value: _selectedCategory ?? _categories.first,
              onChanged: (v) => setState(() => _selectedCategory = v),
            )
          else
            HmChips<HostelCategoryOption>(
              options: [for (final c in _categories) (c, c.name, null)],
              value: _selectedCategory ?? _categories.first,
              onChanged: (v) => setState(() => _selectedCategory = v),
            ),
        ]),
        FormSection(label: 'Location', children: [
          FieldGrid(
            left: HmField(label: 'City', controller: _city, error: _bad.contains('city'), textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('city')),
            right: HmField(label: 'State', controller: _state, error: _bad.contains('state'), textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('state')),
          ),
          HmField(
            label: 'Pincode',
            controller: _pincode,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
            error: _bad.contains('pincode'),
            onChanged: (_) => _clear('pincode'),
          ),
          HmField(label: 'Full address', hint: 'Building, street, landmark', controller: _address, maxLines: 3, minLines: 2, error: _bad.contains('address'), onChanged: (_) => _clear('address')),
        ]),
      ];
}
