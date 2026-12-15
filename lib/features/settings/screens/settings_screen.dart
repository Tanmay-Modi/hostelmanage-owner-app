import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/providers/theme_providers.dart';
import '../../../data/models/hostel_settings.dart';
import 'bank_settings_screen.dart';
import 'email_settings_screen.dart';
import 'gst_settings_screen.dart';
import 'localization_settings_screen.dart';
import 'payment_methods_settings_screen.dart';
import 'razorpay_settings_screen.dart';
import 'sms_settings_screen.dart';
import 'whatsapp_settings_screen.dart';
import '../../../shared/utils/error_message.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';

/// Mobile counterpart of the web's Hostel Settings page — lets an owner
/// configure GST, bank payout details, payment methods, Razorpay, outgoing
/// email, SMS, and WhatsApp without needing a laptop. Email Template
/// management stays web-only (defaults already cover it).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(hostelSettingsProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        data: (settings) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(hostelSettingsProvider),
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              _sectionLabel(context, 'Appearance'),
              SwitchListTile(
                secondary: const Icon(LucideIcons.moon),
                title: const Text('Dark Mode'),
                value: themeMode == ThemeMode.dark,
                onChanged: (enabled) => ref
                    .read(themeModeProvider.notifier)
                    .setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light),
              ),
              _sectionLabel(context, 'General'),
              ListTile(
                leading: const Icon(LucideIcons.globe),
                title: const Text('Localization'),
                subtitle: Text('${settings.currency} · ${settings.timezone}'),
                trailing: const Icon(LucideIcons.chevron_right),
                onTap: () => _push(context, ref, const LocalizationSettingsScreen()),
              ),
              _sectionLabel(context, 'Billing'),
              ListTile(
                leading: const Icon(LucideIcons.receipt),
                title: const Text('GST Details'),
                subtitle: Text(settings.gstin ?? 'Not set'),
                trailing: const Icon(LucideIcons.chevron_right),
                onTap: () => _push(context, ref, const GstSettingsScreen()),
              ),
              ListTile(
                leading: const Icon(LucideIcons.landmark),
                title: const Text('Bank Details'),
                subtitle: Text(settings.hasBankDetails ? 'Configured' : 'Not set'),
                trailing: const Icon(LucideIcons.chevron_right),
                onTap: () => _push(context, ref, const BankSettingsScreen()),
              ),
              ListTile(
                leading: const Icon(LucideIcons.wallet),
                title: const Text('Payment Methods'),
                subtitle: const Text('Which payment options tenants see'),
                trailing: const Icon(LucideIcons.chevron_right),
                onTap: () => _push(context, ref, const PaymentMethodsSettingsScreen()),
              ),
              ListTile(
                leading: const Icon(LucideIcons.credit_card),
                title: const Text('Razorpay'),
                subtitle: Text(settings.razorpayEnabled ? 'Enabled' : 'Disabled'),
                trailing: const Icon(LucideIcons.chevron_right),
                onTap: () => _push(context, ref, const RazorpaySettingsScreen()),
              ),
              _sectionLabel(context, 'Notifications'),
              ListTile(
                leading: const Icon(LucideIcons.mail),
                title: const Text('Email (SMTP)'),
                subtitle: Text(settings.smtpEnabled || settings.smtp2goEnabled ? 'Enabled' : 'Disabled'),
                trailing: const Icon(LucideIcons.chevron_right),
                onTap: () => _push(context, ref, const EmailSettingsScreen()),
              ),
              ListTile(
                leading: const Icon(LucideIcons.message_square),
                title: const Text('SMS'),
                subtitle: Text(settings.smsEnabled ? 'Enabled' : 'Disabled'),
                trailing: const Icon(LucideIcons.chevron_right),
                onTap: () => _push(context, ref, const SmsSettingsScreen()),
              ),
              ListTile(
                leading: const Icon(LucideIcons.message_circle),
                title: const Text('WhatsApp'),
                subtitle: Text(settings.whatsappEnabled ? 'Enabled' : 'Disabled'),
                trailing: const Icon(LucideIcons.chevron_right),
                onTap: () => _push(context, ref, const WhatsappSettingsScreen()),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load settings.'))),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: context.colors.textSecondary, fontWeight: FontWeight.w700),
      ),
    );
  }

  Future<void> _push(BuildContext context, WidgetRef ref, Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute<HostelSettings>(builder: (_) => screen));
    ref.invalidate(hostelSettingsProvider);
  }
}
