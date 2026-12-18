import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/prefs_provider.dart';
import '../../../shared/ui/ui.dart';
import '../../hostels/screens/hostels_screen.dart';
import '../../more/screens/more_screen.dart';
import '../../profile/screens/profile_screen.dart';

/// Prototype `SCREENS.settings` — only the settings the app can honour are
/// shown (appearance is local; notification/rent-automation toggles have no
/// backend yet and are listed in the implementation report).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(uiPrefsProvider);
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
        const GroupLabel('General'),
        HmList(children: [
          nav('building', Tone.indigo, 'Hostel details', () => hmPush(context, const HostelsScreen())),
          nav('user', Tone.indigo, 'Profile', () => hmPush(context, const ProfileScreen())),
        ]),
        const SizedBox(height: 20),
        HmButton(label: 'Sign out', icon: 'logout', kind: BtnKind.danger, block: true, onTap: () => confirmSignOut(context, ref)),
      ],
    );
  }
}
