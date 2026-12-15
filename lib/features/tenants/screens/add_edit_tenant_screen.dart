import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/widgets/app_toast.dart';

const _idProofTypes = {
  'aadhaar': 'Aadhaar Card',
  'pan': 'PAN Card',
  'passport': 'Passport',
  'voter_id': 'Voter ID',
  'driving_license': 'Driving License',
  'college_id': 'College ID',
  'company_id': 'Company ID',
  'selfie': 'Selfie with Aadhaar',
};

class AddEditTenantScreen extends ConsumerStatefulWidget {
  const AddEditTenantScreen({super.key, this.tenant});

  /// Null for "add new", non-null for "edit existing".
  final Tenant? tenant;

  @override
  ConsumerState<AddEditTenantScreen> createState() => _AddEditTenantScreenState();
}

class _AddEditTenantScreenState extends ConsumerState<AddEditTenantScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _firstName = TextEditingController(text: _firstNameOf(widget.tenant?.name));
  late final _lastName = TextEditingController(text: _lastNameOf(widget.tenant?.name));
  late final _email = TextEditingController(text: widget.tenant?.email ?? '');
  late final _phone = TextEditingController(text: widget.tenant?.phone ?? '');
  late final _password = TextEditingController();
  late final _emergencyName = TextEditingController(text: widget.tenant?.emergencyContactName ?? '');
  late final _emergencyPhone = TextEditingController(text: widget.tenant?.emergencyContactPhone ?? '');
  late final _address = TextEditingController(text: widget.tenant?.permanentAddress ?? '');
  String? _idProofType;
  bool _saving = false;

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
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final repo = ref.read(tenantRepositoryProvider);
      if (_isEdit) {
        await repo.update(
          widget.tenant!.id,
          email: _email.text.trim(),
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
          idProofType: _idProofType,
          emergencyContactName: _emergencyName.text.trim().isEmpty ? null : _emergencyName.text.trim(),
          emergencyContactPhone: _emergencyPhone.text.trim().isEmpty ? null : _emergencyPhone.text.trim(),
          permanentAddress: _address.text.trim().isEmpty ? null : _address.text.trim(),
          password: _password.text.trim().isEmpty ? null : _password.text.trim(),
        );
      } else {
        await repo.create(
          email: _email.text.trim(),
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          password: _password.text.trim(),
          phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
          idProofType: _idProofType,
          emergencyContactName: _emergencyName.text.trim().isEmpty ? null : _emergencyName.text.trim(),
          emergencyContactPhone: _emergencyPhone.text.trim().isEmpty ? null : _emergencyPhone.text.trim(),
          permanentAddress: _address.text.trim().isEmpty ? null : _address.text.trim(),
        );
      }
      ref.invalidate(tenantsProvider);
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
      appBar: AppBar(title: Text(_isEdit ? 'Edit Tenant' : 'Add Tenant')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _firstName,
              decoration: const InputDecoration(labelText: 'First name'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _lastName,
              decoration: const InputDecoration(labelText: 'Last name'),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => (v ?? '').contains('@') ? null : 'Enter a valid email',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(
                labelText: _isEdit ? 'New password (leave blank to keep current)' : 'Password',
              ),
              validator: (v) {
                if (!_isEdit && (v ?? '').trim().length < 6) return 'At least 6 characters';
                if (_isEdit && (v ?? '').isNotEmpty && v!.trim().length < 6) return 'At least 6 characters';
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _idProofType,
              decoration: const InputDecoration(labelText: 'ID proof type (optional)'),
              items: _idProofTypes.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (v) => setState(() => _idProofType = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emergencyName,
              decoration: const InputDecoration(labelText: 'Emergency contact name (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emergencyPhone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Emergency contact phone (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Permanent address (optional)'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_isEdit ? 'Save Changes' : 'Add Tenant'),
            ),
          ],
        ),
      ),
    );
  }
}
