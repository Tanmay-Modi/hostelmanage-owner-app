import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/payment.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/ui/ui.dart';
import '../../payments/payment_math.dart';
import '../../payments/widgets/payment_flows.dart';
import 'add_edit_tenant_screen.dart';
import 'tenant_detail_screen.dart';
import '../../../core/l10n/l10n.dart';

/// Opens the add-tenant form and refreshes the list afterwards.
///
/// Uses the app's [ProviderContainer], read while [context] is still mounted,
/// rather than a caller's `WidgetRef`: callers such as the "Create new" sheet
/// are disposed as soon as the flow starts, and a widget's `ref` throws
/// "Cannot use ref after the widget was disposed" once that happens. The
/// container outlives every screen, so the refresh always runs.
Future<void> addTenantFlow(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final saved = await hmPush<bool>(context, const AddEditTenantScreen(), form: true);
  if (saved == true) container.invalidate(tenantsProvider);
}

/// A tenant who currently holds a booking. The `/pg/tenants` list only sends
/// `has_booking` (the `active_booking` details come from the detail endpoint),
/// so check both.
bool tenantIsActive(Tenant t) => t.hasBooking || t.activeBooking != null;

/// `active` (staying now), `unassigned` (added, no bed yet) or `left`.
String tenantStay(Tenant t) => tenantIsActive(t) ? 'active' : (t.stayStatus == 'unassigned' ? 'unassigned' : 'left');
bool tenantKycPending(Tenant t) => t.kycStatus != 'verified' && t.kycStatus != 'approved';

Map<String, String> get _sorts => {
  'name': tr('Name A–Z'),
  'room': tr('Room number'),
  'rent': tr('Rent: high to low'),
  'dues': tr('Dues: high to low'),
  'recent': tr('Recently joined'),
};

class TenantsScreen extends ConsumerStatefulWidget {
  const TenantsScreen({super.key, this.filter});

  /// Initial chip (`all`, `active`, `unassigned`, `paid`, `due`, `overdue`,
  /// `kyc`, `left`).
  final String? filter;

  @override
  ConsumerState<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends ConsumerState<TenantsScreen> {
  late String _filter = widget.filter ?? 'all';
  String _sort = 'name';
  String _q = '';
  int _page = 1;
  final _search = TextEditingController();
  static const _per = 25;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(tenantsProvider);
    ref.invalidate(paymentsProvider);
    await ref.read(tenantsProvider.future);
  }

  Future<void> _sortSheet() async {
    final v = await showHmSheet<String>(
      context,
      title: tr('Sort tenants'),
      builder: (ctx) => HmList(inSheet: true, inset: 14, children: [
        for (final e in _sorts.entries)
          HmCheckRow(
            radio: true,
            checked: _sort == e.key,
            onTap: () => Future.delayed(const Duration(milliseconds: 160), () {
              if (ctx.mounted) Navigator.of(ctx).pop(e.key);
            }),
            child: Text(e.value, style: hmText(15, w: 600, color: ctx.c.text)),
          ),
      ]),
    );
    if (v != null && mounted) setState(() => _sort = v);
  }

  bool _matches(Tenant t, String q) {
    if (t.name.toLowerCase().contains(q) || t.email.toLowerCase().contains(q)) return true;
    if ((t.activeBooking?.roomNumber ?? '').toLowerCase().contains(q)) return true;
    final digits = q.replaceAll(RegExp(r'\D'), '');
    return digits.isNotEmpty && (t.phone ?? '').replaceAll(RegExp(r'\D'), '').contains(digits);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final async = ref.watch(tenantsProvider);
    final payments = ref.watch(paymentsProvider).valueOrNull ?? const <Payment>[];
    final beds = ref.watch(bedsProvider).valueOrNull;
    final everyone = async.valueOrNull ?? const <Tenant>[];
    final active = everyone.where(tenantIsActive).toList();
    final rents = {for (final t in everyone) t.id: tenantRent(t.id, t.name, t.activeBooking?.roomNumber, payments)};
    final unassigned = everyone.where((t) => tenantStay(t) == 'unassigned').toList();
    final gone = everyone.where((t) => tenantStay(t) == 'left').toList();
    final current = [...active, ...unassigned];
    String? st(Tenant t) => tenantIsActive(t) ? rents[t.id]!.state : tenantStay(t);
    int n(String s) => active.where((t) => st(t) == s).length;

    var list = switch (_filter) {
      'active' => active.toList(),
      'unassigned' => unassigned.toList(),
      'left' => gone.toList(),
      'paid' || 'due' || 'overdue' => active.where((t) => st(t) == _filter).toList(),
      'kyc' => current.where(tenantKycPending).toList(),
      _ => everyone.toList(),
    };
    final q = _q.trim().toLowerCase();
    if (q.isNotEmpty) list = list.where((t) => _matches(t, q)).toList();
    final sorters = <String, int Function(Tenant, Tenant)>{
      'name': (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      'room': (a, b) => (a.activeBooking?.roomNumber ?? '').compareTo(b.activeBooking?.roomNumber ?? ''),
      'rent': (a, b) => (b.activeBooking?.monthlyRent ?? 0).compareTo(a.activeBooking?.monthlyRent ?? 0),
      'dues': (a, b) => rents[b.id]!.balance.compareTo(rents[a.id]!.balance),
      'recent': (a, b) => b.createdAt.compareTo(a.createdAt),
    };
    list.sort(sorters[_sort]);

    final vacant = beds?.where((b) => b.status == 'available').length;
    final isEmptyHostel = async.hasValue && everyone.isEmpty;

    Widget body;
    if (async.isLoading && !async.hasValue) {
      body = const SkeletonList(rows: 7, header: false);
    } else if (async.hasError && !async.hasValue) {
      body = ErrorCard(what: 'tenants', onRetry: () => ref.invalidate(tenantsProvider));
    } else if (list.isEmpty) {
      body = q.isNotEmpty
          ? EmptyCard(
              kind: 'search',
              title: tr('No tenants found'),
              message: tr('Nothing matches “{0}”. Try a name, phone number or room.', [_q]),
              action: HmButton(label: tr('Clear search'), kind: BtnKind.soft, size: BtnSize.sm, onTap: () {
                _search.clear();
                setState(() => _q = '');
              }),
            )
          : EmptyCard(
              kind: 'users',
              title: tr('No tenants here'),
              message: tr('There are no tenants in this view right now.'),
              action: HmButton(label: tr('Add tenant'), icon: 'userPlus', size: BtnSize.sm, onTap: () => addTenantFlow(context)),
            );
    } else {
      final shown = list.take(_page * _per).toList();
      final left = list.length - shown.length;
      final anySwipe = shown.any((t) => st(t) == 'due' || st(t) == 'overdue');
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text('${plural(list.length, 'tenant')}${anySwipe ? tr(' · swipe left on a row for quick actions') : ''}', style: T.xs(context, color: c.text2)),
        ),
        HmList(children: [for (final t in shown) TenantRow(tenant: t, state: st(t), rent: rents[t.id]!)]),
        if (left > 0) ...[
          const SizedBox(height: 12),
          HmButton(
            kind: BtnKind.ghost,
            block: true,
            label: tr('Show {0} more', [left < _per ? left : _per]),
            labelWidget: Text.rich(TextSpan(children: [
              TextSpan(text: tr('Show {0} more ', [left < _per ? left : _per])),
              TextSpan(text: tr('({0} left)', [left]), style: TextStyle(color: c.text2)),
            ])),
            onTap: () => setState(() => _page++),
          ),
        ],
      ]);
    }

    return HmScreen(
      title: tr('Tenants'),
      subtitle: async.hasValue && !isEmptyHostel ? Text(tr('{0} total{1}', [everyone.length, vacant != null ? tr(' · {0} available', [plural(vacant, 'bed')]) : ''])) : null,
      onRefresh: _refresh,
      right: [
        if (!isEmptyHostel) HmIconButton(icon: 'sort', iconSize: 21, onTap: _sortSheet, semanticLabel: tr('Sort')),
        HmIconButton(icon: 'plus', iconSize: 24, sw: 2, onTap: () => addTenantFlow(context), semanticLabel: tr('Add tenant')),
      ],
      children: isEmptyHostel
          ? [
              const SizedBox(height: 8),
              EmptyCard(
                kind: 'users',
                title: tr('No tenants yet'),
                message: tr('Add your first tenant to start tracking rent, documents and check-ins.'),
                action: HmButton(label: tr('Add first tenant'), icon: 'userPlus', size: BtnSize.md, onTap: () => addTenantFlow(context)),
              ),
            ]
          : [
              _TenantTotals(
                total: everyone.length,
                staying: active.length,
                noBed: unassigned.length,
                left: gone.length,
                onPick: (f) => setState(() {
                  _filter = f;
                  _page = 1;
                }),
              ),
              const SizedBox(height: 14),
              HmSearchField(
                hint: tr('Search name, phone or room'),
                controller: _search,
                onChanged: (v) => setState(() {
                  _q = v;
                  _page = 1;
                }),
              ),
              const SizedBox(height: 12),
              HmChips<String>(
                value: _filter,
                onChanged: (v) => setState(() {
                  _filter = v;
                  _page = 1;
                }),
                options: [
                  ('all', tr('All'), everyone.length),
                  ('active', tr('Staying'), active.length),
                  ('unassigned', tr('No bed'), unassigned.length),
                  ('paid', tr('Paid'), n('paid')),
                  ('due', tr('Due'), n('due')),
                  ('overdue', tr('Overdue'), n('overdue')),
                  ('kyc', tr('KYC pending'), current.where(tenantKycPending).length),
                  ('left', tr('Checked out'), gone.length),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                child: Row(children: [
                  Pressable(
                    onTap: _sortSheet,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 32),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        HmIcon('sort', size: 14, sw: 2, color: c.text2),
                        const SizedBox(width: 4),
                        Text(_sorts[_sort]!, style: hmText(13, w: 600, color: c.text2)),
                      ]),
                    ),
                  ),
                ]),
              ),
              body,
            ],
    );
  }
}

/// Total tenants, split by where they stand. Each figure filters the list.
class _TenantTotals extends StatelessWidget {
  const _TenantTotals({required this.total, required this.staying, required this.noBed, required this.left, required this.onPick});
  final int total, staying, noBed, left;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget stat(String filter, String label, int n) => HeroStat(
          onTap: () => onPick(filter),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$n', style: hmText(20, w: 800, ls: -.01, color: c.text, tabular: true)),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(12, w: 600, color: c.text2)),
          ]),
        );
    return HeroCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Pressable(
          onTap: () => onPick('all'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('Total tenants'), style: hmText(12.5, w: 600, color: c.text2)),
            CountUp(value: total.toDouble(), format: (v) => '${v.round()}', style: hmText(36, w: 900, ls: -.02, height: 1.1, color: c.text, tabular: true)),
          ]),
        ),
        const SizedBox(height: 12),
        Grid(columns: 3, gap: 8, children: [
          stat('active', tr('Staying'), staying),
          stat('unassigned', tr('No bed'), noBed),
          stat('left', tr('Checked out'), left),
        ]),
      ]),
    );
  }
}

/// `tenantRow()` — avatar, name + flags, room · rent, rent state on the right.
class TenantRow extends ConsumerWidget {
  const TenantRow({super.key, required this.tenant, required this.state, required this.rent});
  final Tenant tenant;
  final String? state;
  final TenantRent rent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final t = tenant;
    final b = t.activeBooking;
    Widget? right;
    if (state == 'due' || state == 'overdue') {
      final od = state == 'overdue';
      final due = rent.nextDue;
      right = Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
        Text(inr(rent.balance), style: hmText(15, w: 700, tabular: true, color: od ? c.danger : c.warning)),
        Text(
          [if (rent.partPaid.isNotEmpty) tr('Part paid'), od ? tr('{0}d late', [rent.daysLate]) : (due != null ? tr('Due {0}', [dfmt(due)]) : tr('Due'))].join(' · '),
          style: T.xs(context, color: c.text2),
        ),
      ]);
    } else if (state != null) {
      right = StatusBadge(state!);
    }
    final front = HmListItem(
      leading: HmAvatar(name: t.name),
      titleWidget: Row(children: [
        Flexible(child: Text(t.name, style: T.liTitle(context), maxLines: 1, overflow: TextOverflow.ellipsis)),
        if (state != 'left' && tenantKycPending(t)) ...[
          const SizedBox(width: 6),
          HmBadge(tr('KYC'), tone: Tone.amber, height: 18, fontSize: 10.5),
        ],
      ]),
      subtitle: b != null ? tr('Room {0} · {1}/mo', [b.roomNumber, inr(b.monthlyRent)]) : ((t.phone ?? '').isNotEmpty ? fmtPhone(t.phone!) : t.email),
      trailing: right,
      onTap: () => hmPush(context, TenantDetailScreen(tenantId: t.id)),
    );
    if (b == null || !(state == 'due' || state == 'overdue')) return front;
    return SwipeRow(actions: [
      SwipeAction(icon: 'rupee', label: tr('Paid'), color: SwipeAction.green, onTap: () {
        closeSwipes();
        recordPaymentFlow(context, tenant: t);
      }),
    ], child: front);
  }
}
