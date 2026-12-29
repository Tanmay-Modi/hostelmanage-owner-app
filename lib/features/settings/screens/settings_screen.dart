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

/// Prototype `SCREENS.settings` — only the settings the app can honour are
/// shown.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _setRentBills(BuildContext context, bool on) async {
    final providers = context.providers;
    if (on) {
      final ok = await confirmDialog(
        context,
        title: 'Make rent bills automatically?',
        message: 'On the 1st of each month, starting next month, every tenant staying with you gets a rent bill. Bills you already added are not made twice.',
        ok: 'Turn on',
        icon: 'calendar',
        danger: false,
      );
      if (!ok || !context.mounted) return;
    }
    await runGuarded(context, () => providers.read(settingsRepositoryProvider).updateRentBills(automatic: on), success: on ? 'Automatic rent bills are on' : 'Automatic rent bills are off');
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
      title: 'Settings',
      children: [
        const GroupLabel('Appearance', margin: EdgeInsets.fromLTRB(4, 4, 4, 8)),
        HmList(children: [
          ToggleRow(
            icon: 'moon',
            tone: Tone.indigo,
            title: 'Dark mode',
            subtitle: 'Easier on the eyes at night',
            value: prefs.dark,
            onChanged: (v) => ctl.setDark(v),
          ),
          ToggleRow(
            icon: 'sparkle',
            tone: Tone.violet,
            title: 'Reduce motion',
            subtitle: 'Minimise animations',
            value: prefs.reduceMotion,
            onChanged: (v) {
              ctl.setReduceMotion(v);
              showToast(context, v ? 'Turned on' : 'Turned off', kind: ToastKind.info);
            },
          ),
        ]),
        const GroupLabel('Money'),
        HmList(children: [
          if (settings?.automaticRentBills case final automatic?)
            ToggleRow(
              icon: 'calendar',
              tone: Tone.green,
              title: 'Automatic rent bills',
              subtitle: automatic ? 'Made for every tenant on the 1st of the month' : 'You add every rent bill yourself',
              value: automatic,
              onChanged: (v) => _setRentBills(context, v),
            ),
          nav('wallet', Tone.blue, 'Payment methods', () => hmPush(context, const PaymentMethodsSettingsScreen(), form: true)),
          nav('globe', Tone.green, 'Online payments', () => hmPush(context, const OnlinePaymentsScreen(), form: true)),
          nav('building', Tone.indigo, 'Bank details', () => hmPush(context, const BankSettingsScreen(), form: true)),
          nav('receipt', Tone.amber, 'GST details', () => hmPush(context, const GstSettingsScreen(), form: true)),
        ]),
        const GroupLabel('General'),
        HmList(children: [
          nav('building', Tone.indigo, 'Hostel details', () => hmPush(context, const HostelsScreen())),
          nav('user', Tone.indigo, 'Profile', () => hmPush(context, const ProfileScreen())),
          nav('mail', Tone.violet, 'Email sender', () => hmPush(context, const EmailSettingsScreen(), form: true)),
        ]),
        const SizedBox(height: 20),
        HmButton(label: 'Sign out', icon: 'logout', kind: BtnKind.danger, block: true, onTap: () => confirmSignOut(context, ref)),
      ],
    );
  }
}
