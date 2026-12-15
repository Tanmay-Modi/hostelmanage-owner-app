import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_toast.dart';

const _currencies = ['INR', 'USD', 'EUR', 'GBP', 'AED', 'NPR', 'BDT'];
const _themes = {'light': 'Light', 'dark': 'Dark', 'system': 'Follow System'};

class LocalizationSettingsScreen extends ConsumerStatefulWidget {
  const LocalizationSettingsScreen({super.key});

  @override
  ConsumerState<LocalizationSettingsScreen> createState() => _LocalizationSettingsScreenState();
}

class _LocalizationSettingsScreenState extends ConsumerState<LocalizationSettingsScreen> {
  String? _currency;
  String? _theme;
  late final TextEditingController _timezone;
  bool _saving = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _timezone = TextEditingController();
  }

  @override
  void dispose() {
    _timezone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).updateLocalization(
            currency: _currency!,
            timezone: _timezone.text.trim(),
            themePreference: _theme!,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(hostelSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Localization')),
      body: settingsAsync.when(
        data: (settings) {
          if (!_initialized) {
            _currency = settings.currency;
            _theme = settings.themePreference;
            _timezone.text = settings.timezone;
            _initialized = true;
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _currency,
                decoration: const InputDecoration(labelText: 'Currency'),
                items: _currencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _currency = v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _timezone,
                decoration: const InputDecoration(
                  labelText: 'Timezone',
                  hintText: 'e.g. Asia/Kolkata',
                  helperText: 'IANA timezone identifier',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _theme,
                decoration: const InputDecoration(labelText: 'Theme'),
                items: _themes.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (v) => setState(() => _theme = v),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save Changes'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load settings.'))),
      ),
    );
  }
}
