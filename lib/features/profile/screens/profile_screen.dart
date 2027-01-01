import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../more/screens/more_screen.dart' show confirmSignOut;
import 'edit_profile_screen.dart';
import '../../../shared/utils/error_message.dart';
import '../../../core/l10n/l10n.dart';

/// Owner profile — built from the prototype's tenant-profile header,
/// KV cards and list components (the prototype has no owner profile screen).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final async = ref.watch(ownerProfileProvider);
    final p = async.valueOrNull;
    return HmScreen(
      title: tr('Profile'),
      large: false,
      hideTabBar: true,
      onRefresh: () async {
        ref.invalidate(ownerProfileProvider);
        await ref.read(ownerProfileProvider.future);
      },
      right: [
        if (p != null)
          HmIconButton(
            icon: 'edit',
            semanticLabel: tr('Edit profile'),
            onTap: () async {
              final providers = context.providers;
              final saved = await hmPush<bool>(context, EditProfileScreen(profile: p), form: true);
              if (saved == true) {
                providers.invalidate(ownerProfileProvider);
                if (context.mounted) showToast(context, tr('Profile updated'));
              }
            },
          ),
      ],
      children: [
        if (p == null && async.hasError)
          ErrorCard(what: 'your profile', onRetry: () => ref.invalidate(ownerProfileProvider))
        else if (p == null)
          const Column(children: [
            Skeleton(width: 84, height: 84, circle: true),
            SizedBox(height: 14),
            Skeleton(width: 180, height: 22),
            SizedBox(height: 28),
            SkeletonList(rows: 3, header: false),
          ])
        else ...[
          FadeInUp(
            child: Column(children: [
              const SizedBox(height: 6),
              HmAvatar(name: p.name, size: 84),
              const SizedBox(height: 12),
              Text(p.name, textAlign: TextAlign.center, style: T.largeTitle(context, size: 26)),
              const SizedBox(height: 2),
              Text(tr('Owner{0}', [p.property != null ? ' · ${p.property!.name}' : '']), textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
            ]),
          ),
          const SizedBox(height: 20),
          HmCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(tr('Contact'), style: hmText(15, w: 700, color: c.text)),
              const SizedBox(height: 8),
              KvList([
                (tr('Email'), p.email.isEmpty ? '—' : p.email),
                (tr('Mobile'), (p.phone ?? '').isEmpty ? '—' : fmtPhone(p.phone!)),
              ]),
            ]),
          ),
          if (p.property != null) ...[
            const SizedBox(height: 12),
            HmCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const HmTile(icon: 'building', tone: Tone.indigo, size: 36, iconSize: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p.property!.name, style: hmText(15, w: 700, color: c.text))),
                ]),
                const SizedBox(height: 8),
                KvList([
                  if ((p.property!.address ?? '').isNotEmpty) (tr('Address'), p.property!.address),
                  if ((p.property!.city ?? '').isNotEmpty) (tr('City'), p.property!.city),
                  if ((p.property!.state ?? '').isNotEmpty) (tr('State'), p.property!.state),
                  if ((p.property!.pincode ?? '').isNotEmpty) (tr('PIN code'), p.property!.pincode),
                ]),
              ]),
            ),
          ],
          const SizedBox(height: 20),
          HmButton(label: tr('Sign out'), icon: 'logout', kind: BtnKind.danger, block: true, onTap: () => confirmSignOut(context, ref)),
        ],
      ],
    );
  }
}
