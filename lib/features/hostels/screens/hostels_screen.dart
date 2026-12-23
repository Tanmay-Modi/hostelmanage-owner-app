import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/hostel_switcher.dart';
import 'add_hostel_screen.dart';

/// Prototype `SCREENS.hostels` — one card per property the owner has.
class HostelsScreen extends ConsumerWidget {
  const HostelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final async = ref.watch(myPropertiesProvider);
    final props = async.valueOrNull;
    // Beds are only loaded for the selected property (see [bedsProvider]), so
    // other properties fall back to the room counts the API sends.
    final beds = ref.watch(bedsProvider).valueOrNull;
    final selectedId = ref.watch(selectedPropertyProvider).valueOrNull?.id;
    return HmScreen(
      title: 'Hostels',
      onRefresh: () => ref.refresh(myPropertiesProvider.future),
      children: [
        if (props == null && async.hasError)
          ErrorCard(what: 'hostels', onRetry: () => ref.invalidate(myPropertiesProvider))
        else if (props == null)
          const SkeletonList(rows: 2, header: false)
        else if (props.isEmpty)
          const EmptyCard(kind: 'box', title: 'No hostels yet', message: 'Your registered hostels will appear here.')
        else
          Column(children: [
            for (var i = 0; i < props.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              Builder(builder: (context) {
                final p = props[i];
                final total = p.totalRooms;
                final occ = (total - p.availableRooms).clamp(0, total);
                // Occupancy by beds, like the dashboard; by rooms when no beds.
                final pBeds = p.id == selectedId && beds != null && beds.isNotEmpty ? beds : null;
                final bedsFilled = pBeds?.where((b) => b.status == 'occupied').length;
                final bedsFree = pBeds?.where((b) => b.status == 'available').length;
                final pct = pBeds != null
                    ? bedsFilled! / pBeds.length * 100
                    : (total == 0 ? 0.0 : occ / total * 100);
                return HmCard(
                  onTap: p.id == selectedId ? null : () => switchHostel(ref, p),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      const HmTile(icon: 'building', tone: Tone.indigo, size: 52, iconSize: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name, style: hmText(15, w: 700, color: c.text)),
                          Text([p.city, p.state].where((s) => s.isNotEmpty).join(', '), style: T.small(context, color: c.text2)),
                        ]),
                      ),
                      if (p.id == selectedId) const HmBadge('Current', tone: Tone.indigo) else HmIcon('right', size: 18, color: c.text3),
                    ]),
                    if (p.blockedReason != null)
                      Padding(padding: const EdgeInsets.only(top: 12), child: Text('Its plan is not active. Open it to see what to do.', style: T.small(context, color: c.danger)))
                    else if (total == 0)
                      Padding(padding: const EdgeInsets.only(top: 12), child: Text('Setup in progress — no rooms yet.', style: T.small(context, color: c.text2)))
                    else ...[
                      const SizedBox(height: 12),
                      Grid(columns: 3, gap: 8, children: [
                        _Stat('Occupancy', '${pct.toStringAsFixed(0)}%'),
                        _Stat('Rooms', '$occ/$total'),
                        pBeds != null ? _Stat('Free beds', '$bedsFree') : _Stat('Available', '${p.availableRooms}'),
                      ]),
                      const SizedBox(height: 8),
                      ProgressBar(value: pct / 100),
                    ],
                  ]),
                );
              }),
            ],
            if (props.length > 1)
              const FieldHint('Tap a hostel to open it. Rooms, tenants and payments are kept separate for each one.'),
          ]),
        if (props != null && ref.watch(canAddHostelProvider)) ...[
          const SizedBox(height: 16),
          HmButton(label: 'Add hostel', icon: 'plus', kind: BtnKind.soft, block: true, onTap: () => hmPush(context, const AddHostelScreen(), form: true)),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.k, this.v);
  final String k, v;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: T.xs(context, color: context.c.text2)),
        Text(v, style: hmText(15, w: 700, color: context.c.text, tabular: true)),
      ]);
}
