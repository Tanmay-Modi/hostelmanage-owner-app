import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bank_settings_screen.dart';
import 'email_settings_screen.dart';
import 'gst_settings_screen.dart';
import 'online_payments_screen.dart';
import 'payment_methods_settings_screen.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/providers/prefs_provider.dart';
import '../../../shared/ui/ui.dart';
import '../../hostels/screens/hostels_screen.dart';
import '../../more/screens/more_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/language_provider.dart';
import '../widgets/language_picker.dart';

/// Prototype `SCREENS.settings` — only the settings the app can honour are
/// shown.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _setRentBills(BuildContext context, bool on) async {
    final providers = context.providers;
    if (on) {
      final ok = await confirmDialog(
        context,
        title: tr('Make rent bills automatically?'),
        message: tr('On the 1st of each month, starting next month, every tenant staying with you gets a rent bill. Bills you already added are not made twice.'),
        ok: tr('Turn on'),
        icon: 'calendar',
        danger: false,
      );
      if (!ok || !context.mounted) return;
    }
    await runGuarded(context, () => providers.read(settingsRepositoryProvider).updateRentBills(automatic: on), success: on ? tr('Automatic rent bills are on') : tr('Automatic rent bills are off'));
    providers.invalidate(hostelSettingsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(uiPrefsProvider);
    final settings = ref.watch(hostelSettingsProvider).valueOrNull;
    final ctl = ref.read(uiPrefsProvider.notifier);
    Widget nav(String icon, Tone tone, String label, VoidCallback onTap) => HmListItem(
          compact: true,
          leading: HmTile(icon: icon, tone: tone, size: 36, iconSize: 17),
          title: label,
          chevron: true,
          onTap: onTap,
        );
    return HmScreen(
      title: tr('Settings'),
      children: [
        GroupLabel(tr('Appearance'), margin: EdgeInsets.fromLTRB(4, 4, 4, 8)),
        HmList(children: [
          ToggleRow(
            icon: 'moon',
            tone: Tone.indigo,
            title: tr('Dark mode'),
            subtitle: tr('Easier on the eyes at night'),
            value: prefs.dark,
            onChanged: (v) => ctl.setDark(v),
          ),
          ToggleRow(
            icon: 'sparkle',
            tone: Tone.violet,
            title: tr('Reduce motion'),
            subtitle: tr('Minimise animations'),
            value: prefs.reduceMotion,
            onChanged: (v) {
              ctl.setReduceMotion(v);
              showToast(context, v ? tr('Turned on') : tr('Turned off'), kind: ToastKind.info);
            },
          ),
        ]),
        GroupLabel(tr('Language')),
        HmList(children: [nav('globe', Tone.blue, ref.watch(languageProvider).label, () => showLanguagePicker(context))]),
        GroupLabel(tr('Money')),
        HmList(children: [
          if (settings?.automaticRentBills case final automatic?)
            ToggleRow(
              icon: 'calendar',
              tone: Tone.green,
              title: tr('Automatic rent bills'),
              subtitle: automatic ? tr('Made for every tenant on the 1st of the month') : tr('You add every rent bill yourself'),
              value: automatic,
              onChanged: (v) => _setRentBills(context, v),
            ),
          nav('wallet', Tone.blue, tr('Payment methods'), () => hmPush(context, const PaymentMethodsSettingsScreen(), form: true)),
          nav('globe', Tone.green, tr('Online payments'), () => hmPush(context, const OnlinePaymentsScreen(), form: true)),
          nav('building', Tone.indigo, tr('Bank details'), () => hmPush(context, const BankSettingsScreen(), form: true)),
          nav('receipt', Tone.amber, tr('GST details'), () => hmPush(context, const GstSettingsScreen(), form: true)),
        ]),
        GroupLabel(tr('General')),
        HmList(children: [
          nav('building', Tone.indigo, tr('Hostel details'), () => hmPush(context, const HostelsScreen())),
          nav('user', Tone.indigo, tr('Profile'), () => hmPush(context, const ProfileScreen())),
          nav('mail', Tone.violet, tr('Email sender'), () => hmPush(context, const EmailSettingsScreen(), form: true)),
        ]),
        const SizedBox(height: 20),
        HmButton(label: tr('Sign out'), icon: 'logout', kind: BtnKind.danger, block: true, onTap: () => confirmSignOut(context, ref)),
      ],
    );
  }
}
