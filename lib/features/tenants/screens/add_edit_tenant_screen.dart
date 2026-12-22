import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/utils/document_number_rules.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/ui/ui.dart';
import 'tenant_detail_screen.dart' show kIdProofTypes;

/// `SCREENS.tenantForm` — add (modal) or edit a tenant. Same fields,
/// validation and repository calls as before; only the presentation changed.
class AddEditTenantScreen extends ConsumerStatefulWidget {
  const AddEditTenantScreen({super.key, this.tenant});

  /// Null for "add new", non-null for "edit existing".
  final Tenant? tenant;

  @override
  ConsumerState<AddEditTenantScreen> createState() => _AddEditTenantScreenState();
}

class _AddEditTenantScreenState extends ConsumerState<AddEditTenantScreen> {
  late final _firstName = TextEditingController(text: _firstNameOf(widget.tenant?.name));
  late final _lastName = TextEditingController(text: _lastNameOf(widget.tenant?.name));
  late final _email = TextEditingController(text: widget.tenant?.email ?? '');
  late final _phone = TextEditingController(text: IndianPhone.local(widget.tenant?.phone));
  late final _password = TextEditingController();
  late final _emergencyName = TextEditingController(text: widget.tenant?.emergencyContactName ?? '');
  late final _emergencyPhone = TextEditingController(text: IndianPhone.local(widget.tenant?.emergencyContactPhone));
  late final _address = TextEditingController(text: widget.tenant?.permanentAddress ?? '');
  late final _idNumber = TextEditingController(text: widget.tenant?.idProofNumber ?? '');
  String? _idProofType;
  Bed? _selectedBed;
  bool _saving = false;
  bool _showPw = false;
  Map<String, String> _errors = {};
  String? _serverError;

  bool get _isEdit => widget.tenant != null;

  static String _firstNameOf(String? name) => name == null ? '' : name.split(' ').first;
  static String _lastNameOf(String? name) =>
      name == null ? '' : (name.split(' ').length > 1 ? name.split(' ').sublist(1).join(' ') : '');

  @override
  void initState() {
    super.initState();
    _idProofType = widget.tenant?.idProofType;
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _emergencyName.dispose();
    _emergencyPhone.dispose();
    _address.dispose();
    _idNumber.dispose();
    super.dispose();
  }

  Map<String, String> _validate() {
    final e = <String, String>{};
    if (_firstName.text.trim().isEmpty) e['first'] = 'First name is required';
    if (_lastName.text.trim().isEmpty) e['last'] = 'Last name is required';
    if (!_email.text.contains('@')) e['email'] = 'Enter a valid email';
    final phoneErr = IndianPhone.validate(_phone.text, required: false);
    if (phoneErr != null) e['phone'] = phoneErr;
    final emergencyErr = IndianPhone.validate(_emergencyPhone.text, required: false);
    if (emergencyErr != null) e['emergencyPhone'] = emergencyErr;
    final pw = _password.text;
    if (!_isEdit && pw.trim().length < 6) e['password'] = 'Password needs at least 6 characters';
    if (_isEdit && pw.isNotEmpty && pw.trim().length < 6) e['password'] = 'Password needs at least 6 characters';
    if (!_idNumberUnchanged) {
      final idErr = DocumentNumberRules.validate(_idProofType, _idNumber.text);
      if (idErr != null) e['idNumber'] = idErr;
    }
    return e;
  }

  /// Editing without touching the type or number keeps the stored value as-is
  /// (the server skips re-validating it too, so older numbers still save).
  bool get _idNumberUnchanged =>
      _isEdit &&
      _idProofType == widget.tenant!.idProofType &&
      _idNumber.text.trim() == (widget.tenant!.idProofNumber ?? '').trim();

  String? get _idNumberPayload {
    if (!DocumentNumberRules.takesNumber(_idProofType)) return null;
    if (_idNumberUnchanged) return widget.tenant!.idProofNumber;
    final v = DocumentNumberRules.normalize(_idProofType, _idNumber.text);
    return v.isEmpty ? null : v;
  }

  Future<void> _submit() async {
    final providers = context.providers;
    FocusScope.of(context).unfocus();
    final errs = _validate();
    setState(() {
      _errors = errs;
      _serverError = null;
    });
    if (errs.isNotEmpty) return;

    setState(() => _saving = true);
    final nav = Navigator.of(context);
    String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    try {
      final repo = ref.read(tenantRepositoryProvider);
      if (_isEdit) {
        await repo.update(
          widget.tenant!.id,
          email: _email.text.trim(),
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          phone: IndianPhone.e164(_phone.text),
          idProofType: _idProofType,
          idProofNumber: _idNumberPayload,
          emergencyContactName: opt(_emergencyName),
          emergencyContactPhone: IndianPhone.e164(_emergencyPhone.text),
          permanentAddress: opt(_address),
          password: opt(_password),
        );
      } else {
        final tenant = await repo.create(
          email: _email.text.trim(),
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          password: _password.text.trim(),
          phone: IndianPhone.e164(_phone.text),
          idProofType: _idProofType,
          idProofNumber: _idNumberPayload,
          emergencyContactName: opt(_emergencyName),
          emergencyContactPhone: IndianPhone.e164(_emergencyPhone.text),
          permanentAddress: opt(_address),
        );
        if (_selectedBed != null) {
          await ref.read(bedRepositoryProvider).assign(_selectedBed!.id, tenant.id);
        }
      }
      providers.invalidate(tenantsProvider);
      if (!mounted) return;
      final name = '${_firstName.text.trim()} ${_lastName.text.trim()}';
      nav.pop(true);
      if (!_isEdit && nav.mounted) showToast(nav.context, '$name added');
    } on ApiException catch (e) {
      if (!mounted) return;
      final idErr = e.fieldErrors?['id_proof_number']?.firstOrNull;
      setState(() {
        _serverError = e.displayMessage;
        if (idErr != null) _errors = {..._errors, 'idNumber': idErr};
      });
      showToast(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickIdProof() async {
    final v = await showHmSheet<String?>(
      context,
      title: 'ID proof type',
      builder: (ctx) => HmList(inSheet: true, inset: 14, children: [
        for (final e in kIdProofTypes.entries)
          HmCheckRow(
            radio: true,
            checked: _idProofType == e.key,
            onTap: () => Navigator.of(ctx).pop(e.key),
            child: Text(e.value, style: hmText(15, w: 600, color: ctx.c.text)),
          ),
      ]),
    );
    if (v != null && v != _idProofType && mounted) {
      setState(() {
        _idProofType = v;
        // A number typed for one document type rarely fits another.
        _idNumber.clear();
        _errors = {..._errors}..remove('idNumber');
      });
    }
  }

  void _clear(String k) {
    if (_errors.containsKey(k)) setState(() => _errors = {..._errors}..remove(k));
  }

  Widget _field(String key, Widget field) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        field,
        if (_errors[key] != null) FieldError(_errors[key]!),
      ]);

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HmScreen(
      title: _isEdit ? 'Edit tenant' : 'Add tenant',
      subtitle: Text(_isEdit ? widget.tenant!.name : 'Check in a new resident · 5 sections'),
      modal: !_isEdit,
      hideTabBar: true,
      backLabel: _isEdit ? 'Back' : 'Cancel',
      sticky: HmButton(
        label: _isEdit ? 'Save changes' : 'Add tenant',
        block: true,
        loading: _saving,
        loadingLabel: 'Saving…',
        onTap: _saving ? null : _submit,
      ),
      children: [
        FormSection(top: 4, label: '1 · Personal details', children: [
          FieldGrid(
            left: _field('first', HmField(label: 'First name *', controller: _firstName, hint: 'e.g. Aarav', error: _errors['first'] != null, textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('first'))),
            right: _field('last', HmField(label: 'Last name *', controller: _lastName, hint: 'e.g. Shah', error: _errors['last'] != null, textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('last'))),
          ),
          HmPhoneField(controller: _phone, hint: '98765 43210', errorText: _errors['phone'], onChanged: (_) => _clear('phone')),
          _field('email', HmField(label: 'Email *', controller: _email, hint: 'name@mail.com', keyboardType: TextInputType.emailAddress, icon: 'mail', error: _errors['email'] != null, onChanged: (_) => _clear('email'))),
        ]),
        if (!_isEdit) FormSection(label: '2 · Room assignment', children: [
          _BedPicker(
            selected: _selectedBed,
            onChanged: (bed) => setState(() => _selectedBed = bed),
          ),
          const FieldHint('Select a bed to assign the tenant immediately after check-in.'),
        ]),
        FormSection(label: _isEdit ? '2 · App login' : '3 · App login', children: [
          _field(
            'password',
            HmField(
              label: _isEdit ? 'New password' : 'Password *',
              controller: _password,
              hint: _isEdit ? 'Leave blank to keep current' : 'At least 6 characters',
              obscure: !_showPw,
              icon: 'lock',
              error: _errors['password'] != null,
              onChanged: (_) => _clear('password'),
              suffix: HmIconButton(icon: 'eye', size: 40, iconSize: 18, color: _showPw ? c.primary : c.text2, onTap: () => setState(() => _showPw = !_showPw), semanticLabel: _showPw ? 'Hide password' : 'Show password'),
            ),
          ),
          if (!_isEdit) const FieldHint('The tenant signs in to the tenant app with their email and this password.'),
        ]),
        FormSection(label: _isEdit ? '3 · Emergency contact' : '4 · Emergency contact', children: [
          HmField(label: 'Contact name', controller: _emergencyName, hint: 'e.g. Mahesh Shah', textCapitalization: TextCapitalization.words),
          HmPhoneField(label: 'Contact mobile', controller: _emergencyPhone, errorText: _errors['emergencyPhone'], onChanged: (_) => _clear('emergencyPhone')),
        ]),
        FormSection(label: _isEdit ? '4 · KYC & address' : '5 · KYC & address', children: [
          HmSelectField(label: 'ID proof type', value: _idProofType == null ? null : (kIdProofTypes[_idProofType] ?? _idProofType), placeholder: 'Choose a document type', onTap: _pickIdProof),
          if (DocumentNumberRules.takesNumber(_idProofType)) ...[
            _field('idNumber', HmField(
              key: ValueKey('idNumber-$_idProofType'),
              label: DocumentNumberRules.ruleFor(_idProofType)!.label,
              controller: _idNumber,
              hint: DocumentNumberRules.ruleFor(_idProofType)!.placeholder,
              keyboardType: DocumentNumberRules.keyboardType(_idProofType),
              inputFormatters: DocumentNumberRules.formatters(_idProofType),
              error: _errors['idNumber'] != null,
              onChanged: (_) => _clear('idNumber'),
            )),
            FieldHint(DocumentNumberRules.ruleFor(_idProofType)!.hint),
          ],
          HmField(label: 'Permanent address', controller: _address, hint: 'House, street, city', maxLines: 3, minLines: 2),
          const FieldHint('Tenants upload their KYC documents from the tenant app. Verify them under KYC.'),
        ]),
        if (_errors.isNotEmpty || _serverError != null) ...[
          const SizedBox(height: 16),
          HmCard(
            border: Border.all(color: c.dangerFill, width: 1.5),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                HmIcon('alert', size: 18, sw: 2, color: c.danger),
                const SizedBox(width: 8),
                Text(_errors.isNotEmpty ? 'Please fix ${plural(_errors.length, 'field')}' : 'Couldn’t save', style: hmText(15, w: 600, color: c.danger)),
              ]),
              const SizedBox(height: 8),
              for (final m in _errors.isNotEmpty ? _errors.values : [_serverError!])
                Padding(
                  padding: const EdgeInsets.only(left: 6, top: 2),
                  child: Text('•  $m', style: T.small(context, color: c.text2)),
                ),
            ]),
          ),
        ],
      ],
    );
  }
}

class _BedPicker extends ConsumerWidget {
  const _BedPicker({required this.selected, required this.onChanged});
  final Bed? selected;
  final ValueChanged<Bed?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propertyId = ref.watch(myFirstPropertyIdProvider).valueOrNull;
    if (propertyId == null) return const SizedBox.shrink();

    return HmSelectField(
      label: 'Assign bed',
      value: selected == null ? null : 'Room ${selected!.roomNumber} · ${selected!.bedCode} · ${inr(selected!.monthlyRent)}/mo',
      placeholder: 'Pick an available bed',
      onTap: () async {
        final beds = await ref.read(bedRepositoryProvider).listAvailableByProperty(propertyId);
        if (!context.mounted) return;
        if (beds.isEmpty) {
          showToast(context, 'No available beds. Create rooms & beds first.', kind: ToastKind.warn);
          return;
        }
        final pick = await showHmSheet<Bed?>(
          context,
          title: 'Available beds',
          builder: (ctx) => HmList(inSheet: true, inset: 14, children: [
            for (final b in beds)
              HmCheckRow(
                radio: true,
                checked: selected?.id == b.id,
                onTap: () => Navigator.of(ctx).pop(b),
                child: Row(children: [
                  Expanded(child: Text('Room ${b.roomNumber} · ${b.bedCode}', style: hmText(15, w: 600, color: ctx.c.text))),
                  Text(inr(b.monthlyRent), style: T.small(context, color: ctx.c.text2)),
                ]),
              ),
          ]),
        );
        if (pick != null) onChanged(pick);
      },
    );
  }
}
