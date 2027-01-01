import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../complaints/widgets/complaint_ui.dart';
import '../../payments/payment_math.dart';
import '../../rooms/screens/room_detail_screen.dart';
import '../../rooms/screens/rooms_screen.dart';
import '../../tenants/screens/tenant_detail_screen.dart';
import '../../tenants/screens/tenants_screen.dart' show tenantStay;
import '../../../core/l10n/l10n.dart';

/// Prototype `SCREENS.search` — searches the data already loaded for the
/// hostel (tenants, rooms, complaints, payments).
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final q = _q.text.trim().toLowerCase();
    final tenants = ref.watch(tenantsProvider).valueOrNull ?? const [];
    final rooms = ref.watch(roomsProvider).valueOrNull ?? const [];
    final beds = ref.watch(bedsProvider).valueOrNull ?? const [];
    final cs = ref.watch(complaintsProvider).valueOrNull ?? const [];
    final pays = ref.watch(paymentsProvider).valueOrNull ?? const [];

    List<Widget> results = [];
    if (q.isEmpty) {
      results = [
        Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 10), child: Text(tr('TRY SEARCHING'), style: T.label(context))),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in ['Overdue', 'Paid', 'UPI', 'Cash'])
            HmChip(label: tr(s), icon: 'history', onTap: () => setState(() => _q.text = s)),
        ]),
      ];
    } else {
      final ts = tenants.where((t) => t.name.toLowerCase().contains(q) || (t.phone ?? '').contains(q) || (t.activeBooking?.roomNumber.toLowerCase().contains(q) ?? false) || t.email.toLowerCase().contains(q)).take(8).toList();
      final rs = rooms.where((r) => r.roomNumber.toLowerCase().contains(q)).take(6).toList();
      final cps = cs.where((x) => x.subject.toLowerCase().contains(q) || x.category.toLowerCase().contains(q) || x.tenantName.toLowerCase().contains(q)).take(5).toList();
      final ps = pays.where((p) => (p.paymentMethod ?? '').toLowerCase() == q || payState(p) == q || p.tenantName.toLowerCase().contains(q)).take(5).toList();
      if (ts.isEmpty && rs.isEmpty && cps.isEmpty && ps.isEmpty) {
        results = [EmptyState(kind: 'search', title: tr('No results'), message: tr('We couldn’t find anything for “{0}”. Check the spelling or try a room number.', [_q.text.trim()]))];
      } else {
        Widget sec(String t, List<Widget> items) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [GroupLabel(t, margin: const EdgeInsets.fromLTRB(4, 16, 4, 8)), HmList(children: items)]);
        results = [
          if (ts.isNotEmpty)
            sec(tr('Tenants'), [
              for (final t in ts)
                HmListItem(
                  compact: true,
                  leading: HmAvatar(name: t.name, size: 34, fontSize: 12.5),
                  title: t.name,
                  subtitle: t.activeBooking != null ? tr('Room {0}', [t.activeBooking!.roomNumber]) : (t.phone ?? ''),
                  trailing: StatusBadge(tenantStay(t)),
                  onTap: () => hmPush(context, TenantDetailScreen(tenantId: t.id)),
                ),
            ]),
          if (rs.isNotEmpty)
            sec(tr('Rooms'), [
              for (final r in rs)
                Builder(builder: (context) {
                  final bs = bedsOf(r, beds);
                  return HmListItem(
                    compact: true,
                    leading: const HmTile(icon: 'door', tone: Tone.blue, size: 36),
                    title: tr('Room {0}', [r.roomNumber]),
                    subtitle: '${tr('{0}/{1} occupied', [bs.where((b) => b.status == 'occupied').length, bs.isEmpty ? r.capacity : bs.length])} · ${floorLabel(r.floor)}',
                    chevron: true,
                    onTap: () => hmPush(context, RoomDetailScreen(roomId: r.id)),
                  );
                }),
            ]),
          if (cps.isNotEmpty)
            sec(tr('Complaints'), [
              for (final x in cps)
                HmListItem(
                  compact: true,
                  leading: HmTile(icon: complaintIcon(x.category), tone: Tone.blue, size: 36),
                  title: x.subject,
                  subtitle: [x.tenantName, if (parseDate(x.createdAt) != null) ago(parseDate(x.createdAt)!)].join(' · '),
                  trailing: StatusBadge(x.status),
                  onTap: () => openComplaint(context, ref, x),
                ),
            ]),
          if (ps.isNotEmpty)
            sec(tr('Payments'), [
              for (final p in ps)
                HmListItem(
                  compact: true,
                  leading: HmAvatar(name: p.tenantName, size: 34, fontSize: 12.5),
                  title: p.tenantName,
                  subtitle: tr('Room {0} · {1}', [p.roomNumber, isPartPaid(p) ? tr('Part paid') : p.paymentMethod ?? tr('Rent')]),
                  trailing: Text(isPartPaid(p) ? tr('{0} left', [inr(leftToPay(p))]) : inr(p.amount), style: hmText(15, w: 700, color: c.text, tabular: true)),
                ),
            ]),
        ];
      }
    }

    return HmScreen(
      title: tr('Search'),
      large: false,
      hideTabBar: true,
      children: [
        Transform.translate(
          offset: const Offset(0, -4),
          child: HmSearchField(hint: tr('Tenants, rooms, payments, complaints'), controller: _q, autofocus: true, onChanged: (_) => setState(() {})),
        ),
        const SizedBox(height: 16),
        ...results,
      ],
    );
  }
}
