import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/utils/idempotency.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/hostel_form.dart';
import '../../../core/l10n/l10n.dart';

/// Adds another hostel to the owner's account and opens it.
class AddHostelScreen extends ConsumerStatefulWidget {
  const AddHostelScreen({super.key});

  @override
  ConsumerState<AddHostelScreen> createState() => _AddHostelScreenState();
}

class _AddHostelScreenState extends ConsumerState<AddHostelScreen> {
  final _hostel = HostelFormData();

  /// The same for a second try, so a lost answer can't add the hostel twice.
  final _saveKey = newIdempotencyKey();
  bool _saving = false;
  String? _err;

  @override
  void dispose() {
    _hostel.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final err = _hostel.validate();
    setState(() => _err = err);
    if (err != null) return;

    setState(() => _saving = true);
    final session = ref.read(sessionControllerProvider.notifier);
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final id = await ref.read(propertyRepositoryProvider).create(
            name: _hostel.name.text.trim(),
            categoryId: _hostel.category!.id,
            address: _hostel.address.text.trim(),
            city: _hostel.city.text.trim(),
            state: _hostel.state.text.trim(),
            pincode: _hostel.pincode.text.trim(),
            idempotencyKey: _saveKey,
          );
      container.invalidate(myPropertiesProvider);
      await session.openHostel(id);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _err = friendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return HmScreen(
      title: tr('Add hostel'),
      subtitle: Text(tr('On the same account')),
      modal: true,
      hideTabBar: true,
      backLabel: tr('Cancel'),
      sticky: HmButton(
        label: tr('Add hostel'),
        block: true,
        loading: _saving,
        loadingLabel: tr('Adding…'),
        onTap: _saving ? null : _submit,
      ),
      children: [
        HostelFormFields(data: _hostel, onChanged: () => setState(() => _err = null)),
        FieldHint(tr('The new hostel starts on its own free trial and needs its own plan after that. Its rooms, tenants and payments stay separate from your other hostels.')),
        if (_err != null) Padding(padding: const EdgeInsets.only(top: 10), child: FieldError(_err!)),
      ],
    );
  }
}
