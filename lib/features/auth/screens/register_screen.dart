import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/auth_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../hostels/widgets/hostel_form.dart';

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
  final _hostel = HostelFormData();
  final _scroll = ScrollController();

  bool _saving = false;
  int _step = 1;
  String? _err;
  final Set<String> _bad = {};

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _email, _phone]) {
      c.dispose();
    }
    _hostel.dispose();
    _scroll.dispose();
    super.dispose();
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
      err = _hostel.validate();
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
    setState(() => _saving = true);
    final phone = IndianPhone.e164(_phone.text)!;
    try {
      await ref.read(otpAuthRepositoryProvider).register(
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            email: _email.text.trim(),
            phone: phone,
            hostelName: _hostel.name.text.trim(),
            categoryId: _hostel.category!.id,
            address: _hostel.address.text.trim(),
            city: _hostel.city.text.trim(),
            state: _hostel.state.text.trim(),
            pincode: _hostel.pincode.text.trim(),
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
        if (_step == 1) ..._ownerStep(context) else HostelFormFields(data: _hostel, onChanged: () => setState(() => _err = null)),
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
}
