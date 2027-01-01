import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'change_phone_screen.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/owner_profile.dart';
import '../../../shared/ui/ui.dart';
import '../../../core/l10n/l10n.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final OwnerProfile profile;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final _firstName = TextEditingController(text: _firstNameOf(widget.profile.name));
  late final _lastName = TextEditingController(text: _lastNameOf(widget.profile.name));
  late final _phone = TextEditingController(text: IndianPhone.local(widget.profile.phone));
  late final _email = TextEditingController(text: widget.profile.email);
  bool _saving = false;
  Map<String, String> _errors = {};

  static String _firstNameOf(String name) => name.split(' ').first;
  static String _lastNameOf(String name) => name.split(' ').length > 1 ? name.split(' ').sublist(1).join(' ') : '';

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _changePhone() async {
    final providers = context.providers;
    if (await hmPush<bool>(context, const ChangePhoneScreen(), form: true) != true) return;
    providers.invalidate(ownerProfileProvider);
    if (!mounted) return;
    showToast(context, tr('Mobile number changed'));
    final profile = await providers.read(ownerProfileProvider.future);
    if (mounted) _phone.text = IndianPhone.local(profile.phone);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final e = <String, String>{
      if (_firstName.text.trim().isEmpty) 'first': tr('First name is required'),
      if (_lastName.text.trim().isEmpty) 'last': tr('Last name is required'),
    };
    setState(() => _errors = e);
    if (e.isNotEmpty) return;

    setState(() => _saving = true);
    try {
      await ref.read(profileRepositoryProvider).update(
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      showToast(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HmScreen(
      title: tr('Edit profile'),
      large: false,
      hideTabBar: true,
      sticky: HmButton(label: tr('Save changes'), block: true, loading: _saving, loadingLabel: tr('Saving…'), onTap: _saving ? null : _submit),
      children: [
        FormSection(top: 8, label: tr('Your details'), children: [
          FieldGrid(
            left: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              HmField(label: tr('First name'), controller: _firstName, error: _errors['first'] != null, textCapitalization: TextCapitalization.words),
              if (_errors['first'] != null) FieldError(_errors['first']!),
            ]),
            right: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              HmField(label: tr('Last name'), controller: _lastName, error: _errors['last'] != null, textCapitalization: TextCapitalization.words),
              if (_errors['last'] != null) FieldError(_errors['last']!),
            ]),
          ),
          HmPhoneField(controller: _phone, enabled: false),
          HmButton(label: tr('Change mobile number'), icon: 'phone', kind: BtnKind.soft, block: true, onTap: _saving ? null : _changePhone),
          HmField(label: tr('Email'), controller: _email, icon: 'mail', readOnly: true, enabled: false),
          FieldHint(tr('Email can’t be changed from the app.')),
        ]),
      ],
    );
  }
}
