import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/staff.dart';
import '../../../shared/ui/ui.dart';
import '../../payments/widgets/money_sheets.dart' show isoDay;
import '../../../core/l10n/l10n.dart';

/// Adds a staff member, or changes [staff]. Pops with true when saved.
class StaffFormScreen extends ConsumerStatefulWidget {
  const StaffFormScreen({super.key, this.staff});

  final Staff? staff;

  @override
  ConsumerState<StaffFormScreen> createState() => _StaffFormScreenState();
}

class _StaffFormScreenState extends ConsumerState<StaffFormScreen> {
  late final _staff = widget.staff;
  late final _firstName = TextEditingController(text: _staff?.firstName);
  late final _lastName = TextEditingController(text: _staff?.lastName);
  late final _role = TextEditingController(text: _staff?.role);
  late final _department = TextEditingController(text: _staff?.department);
  late final _salary = TextEditingController(text: _staff == null ? null : _staff.monthlySalary.toStringAsFixed(_staff.monthlySalary % 1 == 0 ? 0 : 2));
  late final _phone = TextEditingController(text: IndianPhone.local(_staff?.phone));
  late final _email = TextEditingController(text: _staff?.email);
  late DateTime _joinedOn = DateTime.tryParse(_staff?.joinedOn ?? '') ?? DateTime.now();
  late bool _active = _staff == null || _staff.status == 'active';
  late bool _appAccess = _staff?.appAccess ?? false;
  bool _saving = false;
  String? _phoneError;
  String? _error;

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _role, _department, _salary, _phone, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _problem(double? salary) {
    if (_firstName.text.trim().isEmpty || _lastName.text.trim().isEmpty) return tr('Enter the first and last name.');
    if (_role.text.trim().isEmpty) return tr('Enter the role, for example Caretaker.');
    if (salary == null || salary < 0) return tr('Enter the monthly salary as a number.');
    if (_email.text.trim().isNotEmpty && !_email.text.contains('@')) return tr('Enter a valid email address.');
    if (_appAccess && _phone.text.isEmpty) return tr('Staff sign in to the app with their mobile number. Please enter it.');
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    final salary = _salary.text.trim().isEmpty ? 0.0 : double.tryParse(_salary.text.trim().replaceAll(',', ''));
    final phoneError = IndianPhone.validate(_phone.text, required: false);
    final problem = phoneError == null ? _problem(salary) : null;
    setState(() {
      _phoneError = phoneError;
      _error = problem;
    });
    if (phoneError != null || problem != null) return;

    setState(() => _saving = true);
    // Read everything from `ref` before the first await: the screen can be
    // popped while a request is in flight, and `ref` is unusable after that.
    final repo = ref.read(staffRepositoryProvider);
    final hostelId = ref.read(myFirstPropertyIdProvider.future);
    // The server clears a field that is sent empty.
    final data = {
      'firstName': _firstName.text.trim(),
      'lastName': _lastName.text.trim(),
      'role': _role.text.trim(),
      'department': _department.text.trim(),
      'monthlySalary': salary,
      'joinedOn': isoDay(_joinedOn),
      'phone': IndianPhone.e164(_phone.text) ?? '',
      'email': _email.text.trim(),
      'appAccess': _appAccess,
    };
    try {
      final staff = _staff;
      if (staff == null) {
        await repo.create({...data, 'propertyId': await hostelId});
      } else {
        await repo.update(staff.id, {...data, 'status': _active ? 'active' : 'inactive'});
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickJoinedOn() async {
    final picked = await showDatePicker(context: context, initialDate: _joinedOn, firstDate: DateTime(1990), lastDate: DateTime.now().add(const Duration(days: 365)));
    if (picked != null && mounted) setState(() => _joinedOn = picked);
  }

  @override
  Widget build(BuildContext context) {
    return HmScreen(
      title: _staff == null ? tr('Add staff') : tr('Edit staff'),
      large: false,
      hideTabBar: true,
      sticky: HmButton(label: tr('Save'), block: true, loading: _saving, loadingLabel: tr('Saving…'), onTap: _saving ? null : _save),
      children: [
        FormSection(top: 8, label: tr('Details'), children: [
          FieldGrid(
            left: HmField(label: tr('First name'), controller: _firstName, textCapitalization: TextCapitalization.words),
            right: HmField(label: tr('Last name'), controller: _lastName, textCapitalization: TextCapitalization.words),
          ),
          FieldGrid(
            left: HmField(label: tr('Role'), hint: tr('Caretaker'), controller: _role, textCapitalization: TextCapitalization.words),
            right: HmField(label: tr('Department'), hint: tr('Optional'), controller: _department, textCapitalization: TextCapitalization.words),
          ),
          FieldGrid(
            left: HmField(label: tr('Monthly salary'), prefixText: '₹', controller: _salary, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            right: HmSelectField(label: tr('Joined on'), value: dfmt(_joinedOn, year: true), onTap: _pickJoinedOn),
          ),
        ]),
        FormSection(label: tr('Contact'), children: [
          HmPhoneField(
            controller: _phone,
            label: tr('Mobile number (optional)'),
            errorText: _phoneError,
            onChanged: (_) => _phoneError == null ? null : setState(() => _phoneError = null),
          ),
          HmField(label: tr('Email (optional)'), controller: _email, keyboardType: TextInputType.emailAddress),
        ]),
        GroupLabel(tr('Access')),
        HmList(children: [
          ToggleRow(
            icon: 'qr',
            tone: Tone.violet,
            title: tr('Staff app access'),
            subtitle: tr('Can sign in with their number and check gate passes'),
            value: _appAccess,
            onChanged: (v) => setState(() => _appAccess = v),
          ),
          if (_staff != null)
            ToggleRow(
              icon: 'user',
              tone: Tone.green,
              title: tr('Works here'),
              subtitle: tr('Turn off when they leave. They can’t sign in any more.'),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
        ]),
        if (_error != null) FieldError(_error!, top: 12),
      ],
    );
  }
}
