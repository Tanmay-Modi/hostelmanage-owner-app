import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../data/models/property.dart';
import '../../../shared/ui/ui.dart';
import '../screens/add_hostel_screen.dart';

/// Opens [hostel] unless it is the one already on screen.
void switchHostel(WidgetRef ref, Property hostel) {
  if (hostel.id == ref.read(selectedPropertyProvider).valueOrNull?.id) return;
  ref.read(sessionControllerProvider.notifier).openHostel(hostel.id);
}

/// Bottom sheet from the hostel name on Home: pick a hostel, or add one.
void showHostelSwitcher(BuildContext context) {
  showHmSheet<void>(context, title: 'Your hostels', builder: (ctx) => _HostelSwitcher(page: context));
}

class _HostelSwitcher extends ConsumerWidget {
  const _HostelSwitcher({required this.page});

  /// The page under the sheet, where "Add hostel" opens.
  final BuildContext page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final hostels = ref.watch(myPropertiesProvider).valueOrNull ?? const <Property>[];
    final selectedId = ref.watch(selectedPropertyProvider).valueOrNull?.id;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      HmList(inSheet: true, children: [
        for (final p in hostels)
          HmListItem(
            leading: const HmTile(icon: 'building', tone: Tone.indigo, iconSize: 19),
            title: p.name,
            subtitle: [
              p.city,
              if (p.blockedReason != null)
                'Plan not active'
              else if (p.totalRooms > 0)
                '${p.totalRooms - p.availableRooms}/${p.totalRooms} rooms filled',
            ].where((s) => s.isNotEmpty).join(' · '),
            trailing: p.id == selectedId ? HmIcon('checkCircle', size: 22, sw: 2, color: c.primary) : null,
            onTap: () {
              Navigator.of(context).pop();
              switchHostel(ref, p);
            },
          ),
      ]),
      if (ref.watch(canAddHostelProvider)) ...[
        const SizedBox(height: 12),
        HmButton(
          label: 'Add hostel',
          icon: 'plus',
          kind: BtnKind.soft,
          block: true,
          onTap: () {
            Navigator.of(context).pop();
            if (page.mounted) hmPush(page, const AddHostelScreen(), form: true);
          },
        ),
      ],
    ]);
  }
}
