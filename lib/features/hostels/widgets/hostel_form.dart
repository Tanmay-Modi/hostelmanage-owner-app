import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/repositories/otp_auth_repository.dart';
import '../../../shared/ui/ui.dart';
import '../../../core/l10n/l10n.dart';

/// What the owner typed for a hostel, on sign-up and on "Add hostel".
class HostelFormData {
  final name = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final pincode = TextEditingController();
  final address = TextEditingController();
  HostelCategoryOption? category;

  final Set<String> bad = {};

  /// Marks the fields to fix and returns the first problem, or null.
  String? validate() {
    bad.clear();
    String? err;
    void need(String key, bool ok, String msg) {
      if (ok) return;
      bad.add(key);
      err ??= msg;
    }

    need('name', name.text.trim().isNotEmpty, tr('Please enter your hostel name'));
    need('type', category != null, tr('Choose a hostel type'));
    need('city', city.text.trim().isNotEmpty, tr('Please enter the city'));
    need('state', state.text.trim().isNotEmpty, tr('Please enter the state'));
    need('pincode', pincode.text.trim().length >= 4, tr('Enter a valid pincode'));
    need('address', address.text.trim().isNotEmpty, tr('Please enter the full address'));
    return err;
  }

  void dispose() {
    for (final c in [name, city, state, pincode, address]) {
      c.dispose();
    }
  }
}

class HostelFormFields extends ConsumerStatefulWidget {
  const HostelFormFields({super.key, required this.data, required this.onChanged});

  final HostelFormData data;

  /// Called when a field marked as wrong is edited, or the type changes.
  final VoidCallback onChanged;

  @override
  ConsumerState<HostelFormFields> createState() => _HostelFormFieldsState();
}

class _HostelFormFieldsState extends ConsumerState<HostelFormFields> {
  List<HostelCategoryOption> _categories = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final categories = await ref.read(otpAuthRepositoryProvider).fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        widget.data.category = categories.where((c) => c.id == widget.data.category?.id).firstOrNull ?? categories.firstOrNull;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showToast(context, friendlyError(e), kind: ToastKind.error);
    }
  }

  void _pick(HostelCategoryOption v) {
    setState(() => widget.data.category = v);
    _clear('type');
  }

  void _clear(String key) {
    if (widget.data.bad.remove(key)) widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FormSection(label: tr('Your hostel'), children: [
        HmField(label: tr('Hostel name'), hint: tr('e.g. Skyline Residency'), controller: d.name, error: d.bad.contains('name'), textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('name')),
      ]),
      FormSection(label: tr('Hostel type'), children: [
        if (_loading)
          const Skeleton(height: 38, radius: 999)
        else if (_categories.isEmpty)
          ErrorCard(what: 'hostel types', onRetry: _load)
        else if (_categories.length <= 4)
          HmSegmented<HostelCategoryOption>(
            options: [for (final c in _categories) (c, c.name)],
            value: d.category ?? _categories.first,
            onChanged: _pick,
          )
        else
          HmChips<HostelCategoryOption>(
            options: [for (final c in _categories) (c, c.name, null)],
            value: d.category ?? _categories.first,
            onChanged: _pick,
          ),
      ]),
      FormSection(label: tr('Location'), children: [
        FieldGrid(
          left: HmField(label: tr('City'), controller: d.city, error: d.bad.contains('city'), textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('city')),
          right: HmField(label: tr('State'), controller: d.state, error: d.bad.contains('state'), textCapitalization: TextCapitalization.words, onChanged: (_) => _clear('state')),
        ),
        HmField(
          label: tr('Pincode'),
          controller: d.pincode,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
          error: d.bad.contains('pincode'),
          onChanged: (_) => _clear('pincode'),
        ),
        HmField(label: tr('Full address'), hint: tr('Building, street, landmark'), controller: d.address, maxLines: 3, minLines: 2, error: d.bad.contains('address'), onChanged: (_) => _clear('address')),
      ]),
    ]);
  }
}
