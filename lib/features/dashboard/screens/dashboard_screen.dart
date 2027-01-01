import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/app_notification.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/online_payment_settings.dart';
import '../../../shared/ui/ui.dart';
import '../../hostels/widgets/hostel_switcher.dart';
import '../../complaints/screens/complaints_screen.dart';
import '../../gate_pass/screens/gate_passes_screen.dart';
import '../../kyc/screens/kyc_screen.dart';
import '../../move_out/screens/move_outs_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../payments/payment_math.dart';
import '../../payments/widgets/payment_flows.dart';
import '../../shell/screens/owner_shell.dart';
import '../../profile/screens/profile_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../rooms/screens/rooms_screen.dart';
import '../../search/screens/search_screen.dart';
import '../../settings/screens/online_payments_screen.dart';
import '../../staff/screens/staff_screen.dart';
import '../../tenants/screens/add_edit_tenant_screen.dart';
import '../../tenants/screens/tenants_screen.dart';
import '../../../core/l10n/l10n.dart';

String greeting([DateTime? now]) {
  final h = (now ?? DateTime.now()).hour;
  return h < 12 ? tr('Good morning') : (h < 17 ? tr('Good afternoon') : tr('Good evening'));
}

/// Notification type → (icon, tone) — the prototype's `ACT_IC`.
(String, Tone) notificationIcon(AppNotification n) {
  final t = '${n.type} ${n.title}'.toLowerCase();
  if (t.contains('pay') || t.contains('rent') || t.contains('invoice')) return ('rupee', Tone.green);
  if (t.contains('complaint') || t.contains('maint')) return ('wrench', Tone.blue);
  if (t.contains('gate')) return ('qr', Tone.violet);
  if (t.contains('move') || t.contains('check')) return ('logout', Tone.slate);
  if (t.contains('kyc') || t.contains('document')) return ('idcard', Tone.amber);
  if (t.contains('tenant') || t.contains('booking')) return ('userPlus', Tone.indigo);
  if (t.contains('room') || t.contains('bed')) return ('door', Tone.blue);
  return ('info', Tone.slate);
}

class _Occ {
  _Occ(List<Bed> beds, Map<String, dynamic> report) {
    if (beds.isNotEmpty) {
      total = beds.length;
      occ = beds.where((b) => b.status == 'occupied').length;
      vac = beds.where((b) => b.status == 'available').length;
      mnt = beds.where((b) => b.status == 'maintenance').length;
      vacRooms = beds.where((b) => b.status == 'available').map((b) => b.roomId ?? b.roomNumber).toSet().length;
    } else {
      total = (report['total_beds'] as num?)?.toInt() ?? 0;
      occ = (report['occupied_beds'] as num?)?.toInt() ?? 0;
      vac = (total - occ).clamp(0, total);
    }
  }
  int total = 0, occ = 0, vac = 0, mnt = 0, vacRooms = 0;
  double get pct => total == 0 ? 0 : occ / total * 100;
}

/// Prototype `SCREENS.home`.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    for (final p in [paymentsProvider, bedsProvider, tenantsProvider, roomsProvider, kycDocumentsProvider, complaintsProvider, gatePassesProvider, moveOutRequestsProvider, notificationsProvider, unreadNotificationCountProvider, propertyReportProvider]) {
      ref.invalidate(p);
    }
    ref.invalidate(myPropertiesProvider);
    ref.invalidate(onlinePaymentSettingsProvider);
    await Future.wait([ref.read(paymentsProvider.future), ref.read(bedsProvider.future)]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paysA = ref.watch(paymentsProvider);
    final bedsA = ref.watch(bedsProvider);
    final tenantsA = ref.watch(tenantsProvider);
    final roomsA = ref.watch(roomsProvider);
    final loading = (!paysA.hasValue && paysA.isLoading) || (!bedsA.hasValue && bedsA.isLoading) || (!tenantsA.hasValue && tenantsA.isLoading);

    final List<Widget> body;
    if (loading) {
      body = [const _HomeSkeleton()];
    } else if ((tenantsA.valueOrNull?.isEmpty ?? false) && (roomsA.valueOrNull?.isEmpty ?? false)) {
      body = [const _Header(), const _Onboarding()];
    } else {
      body = [const _Header(), const _Body()];
    }
    return HmScreen(
      title: tr('Home'),
      large: false,
      flush: true,
      onRefresh: () => _refresh(ref),
      children: body,
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final name = ref.watch(sessionControllerProvider).session?.name ?? '';
    final first = name.trim().split(RegExp(r'\s+')).first;
    final unread = ref.watch(unreadNotificationCountProvider).valueOrNull ?? 0;
    final propName = ref.watch(selectedPropertyProvider).valueOrNull?.name ?? '…';
    final now = DateTime.now();
    final narrow = MediaQuery.sizeOf(context).width <= 360;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(children: [
          Pressable(
            onTap: () => hmPush(context, const ProfileScreen()),
            child: Semantics(label: tr('Open profile'), button: true, child: HmAvatar(name: name.isEmpty ? '?' : name, index: 0, size: 46)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${greeting(now)},', style: hmText(15, w: 600, color: c.text2)),
              Text(first.isEmpty ? tr('Owner') : first, maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(narrow ? 23 : 28, w: 900, ls: -.02, height: 1.1, color: c.text)),
            ]),
          ),
          const SizedBox(width: 12),
          HmIconButton(icon: 'search', filled: true, semanticLabel: tr('Search'), onTap: () => hmPush(context, const SearchScreen())),
          const SizedBox(width: 12),
          HmIconButton(
            icon: 'bell',
            filled: true,
            badge: unread > 0 ? unread : null,
            badgeBorder: c.card,
            semanticLabel: tr('Notifications, {0} unread', [unread]),
            onTap: () async {
              final providers = context.providers;
              await hmPush(context, const NotificationsScreen());
              providers.invalidate(unreadNotificationCountProvider);
            },
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(
          child: Pressable(
            onTap: () => showHostelSwitcher(context),
            child: Container(
              height: 34,
              padding: const EdgeInsets.fromLTRB(6, 0, 10, 0),
              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(999), boxShadow: c.sh1),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(color: c.primarySoft, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: HmIcon('building', size: 13, sw: 2, color: c.primary),
                ),
                const SizedBox(width: 6),
                Flexible(child: Text(propName, maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(13, w: 600, color: c.text))),
                const SizedBox(width: 6),
                HmIcon('down', size: 15, sw: 2.2, color: c.text),
              ]),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${kShortDays[now.weekday - 1]}, ${now.day} ${kMonths[now.month - 1]}', style: hmText(12, w: 600, color: c.text2)),
      ])),
    ]);
  }
}

/// Total tenants on Home; opens the full tenant list.
class _TenantsTile extends StatelessWidget {
  const _TenantsTile({required this.total, required this.staying, required this.noBed, required this.onTap});
  final int total, staying, noBed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return FinTile(color: c.sky, flat: true, onTap: onTap, children: [
      Row(children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(color: c.glass, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: HmIcon('users', size: 21, color: c.info),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('Total tenants'), style: hmText(13, w: 700, color: c.info)),
            Text(tr('{0} staying · {1} without a bed', [staying, noBed]), style: T.small(context, color: c.text2)),
          ]),
        ),
        const SizedBox(width: 8),
        CountUp(value: total.toDouble(), format: (v) => '${v.round()}', style: hmText(32, w: 900, height: 1, color: c.text, tabular: true)),
        const SizedBox(width: 6),
        HmIcon('right', size: 16, color: c.text),
      ]),
    ]);
  }
}

/// Money tenants paid online this month, or the way to set it up.
class _OnlinePaymentsTile extends StatelessWidget {
  const _OnlinePaymentsTile({required this.month, required this.onTap});
  final OnlinePaymentsMonth? month;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final m = month;
    return FinTile(color: c.lilac, flat: true, onTap: onTap, children: [
      Row(children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(color: c.glass, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: HmIcon('rupee', size: 21, color: c.violet),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m == null ? tr('Let tenants pay online') : tr('Paid online this month'), style: hmText(13, w: 700, color: c.violet)),
            if (m == null)
              Text(tr('Add your payout details once, for all your hostels.'), style: T.small(context, color: c.text2))
            else ...[
              Text(tr('{0} · {1} fees', [plural(m.count, 'payment'), inr(m.deductions)]), style: T.small(context, color: c.text2)),
              Text(tr('You get {0}', [inr(m.ownerShare)]), style: T.small(context, color: c.text2)),
              if (m.waiting > 0) Text(tr('{0} not sent yet', [inr(m.waiting)]), style: T.small(context, color: c.text2)),
              if (m.testMode) Text(tr('Test mode, no real money'), style: T.xs(context, color: c.text2)),
            ],
          ]),
        ),
        const SizedBox(width: 8),
        if (m != null) ...[
          Text(inr(m.paid), style: hmText(20, w: 800, color: c.text, tabular: true)),
          const SizedBox(width: 6),
        ],
        HmIcon('right', size: 16, color: c.text),
      ]),
    ]);
  }
}

class _Body extends ConsumerWidget {
  const _Body();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final pays = ref.watch(paymentsProvider).valueOrNull ?? const [];
    final beds = ref.watch(bedsProvider).valueOrNull ?? const [];
    final tenants = ref.watch(tenantsProvider).valueOrNull ?? const [];
    final report = ref.watch(propertyReportProvider).valueOrNull;
    final kyc = ref.watch(kycDocumentsProvider).valueOrNull ?? const [];
    final cs = ref.watch(complaintsProvider).valueOrNull ?? const [];
    final gp = ref.watch(gatePassesProvider).valueOrNull ?? const [];
    final mo = ref.watch(moveOutRequestsProvider).valueOrNull ?? const [];
    final notes = ref.watch(notificationsProvider).valueOrNull;
    final online = ref.watch(onlinePaymentSettingsProvider).valueOrNull;

    final now = DateTime.now();
    final f = MonthFin(thisMonth(), pays);
    final mon = lastMonths(pays);
    final o = _Occ(beds, report?.occupancy ?? const {});
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final cmpOpen = cs.where((x) => x.status == 'open' || x.status == 'in_progress').toList();
    final kycN = kyc.where((k) => k.overallStatus == 'pending' || k.overallStatus == 'submitted').length;
    final gpN = gp.where((g) => g.status == 'pending').length;
    void go(Widget w, {bool form = false}) => hmPush(context, w, form: form);

    final att = <(String, Color, Color, String, String, int, VoidCallback)>[
      ('alert', c.blush, c.danger, tr('Overdue rent'), tr('{0} to collect', [inrS(f.overdue)]), f.odN, () => HmShell.go(HmShell.payments)),
      ('idcard', c.butter, c.warning, tr('KYC to verify'), tr('New uploads'), kycN, () => go(const KycScreen())),
      ('wrench', c.sky, c.info, tr('Complaints'), tr('{0} in progress', [cmpOpen.where((x) => x.status == 'in_progress').length]), cmpOpen.length, () => go(const ComplaintsScreen())),
      ('qr', c.lilac, c.violet, tr('Gate passes'), tr('Waiting for you'), gpN, () => go(const GatePassesScreen())),
      ('logout', c.peach, c.primary, tr('Check-outs'), tr('Awaiting review'), mo.length, () => go(const MoveOutsScreen())),
    ].where((a) => a.$6 > 0).toList();

    final qa = <(String, String, Color, Color, VoidCallback)>[
      ('userPlus', tr('Add tenant'), c.peach, c.primary, () => go(const AddEditTenantScreen(), form: true)),
      ('rupee', tr('Record payment'), c.mint, c.success, () => recordPaymentFlow(context)),
      ('qr', tr('Gate pass'), c.lilac, c.violet, () => go(const GatePassesScreen())),
      ('door', tr('Add room'), c.sky, c.info, () => createRoomFlow(context)),
      ('chart', tr('Reports'), c.tealSoft, c.teal, () => go(const ReportsScreen())),
      ('briefcase', tr('Staff'), c.butter, c.warning, () => go(const StaffScreen())),
    ];

    final monthName = kFullMonths[now.month - 1];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 16),
      FadeInUp(
        duration: const Duration(milliseconds: 400),
        child: HeroCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(child: Text(tr('{0} rent', [monthName]), style: hmText(15, w: 800, color: c.text))),
              HmBadge(tr('Day {0} of {1}', [now.day, daysInMonth]), icon: 'calendar', height: 26, padding: 10, bg: c.glass, fg: c.primaryInk),
            ]),
            const SizedBox(height: 14),
            Text(tr('Collected so far'), style: hmText(12.5, w: 600, color: c.text2)),
            CountUp(value: f.collected, format: (v) => inr(v), style: hmText(36, w: 900, ls: -.02, height: 1.1, color: c.text, tabular: true)),
            const SizedBox(height: 2),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: inr(f.expected), style: TextStyle(color: c.text, fontWeight: FontWeight.w700)),
                TextSpan(text: tr(' expected · ')),
                TextSpan(text: tr('{0}% paid', [f.pct.round()]), style: TextStyle(color: c.primaryInk, fontWeight: FontWeight.w700)),
              ]),
              style: T.small(context, color: c.text2),
            ),
            if (f.forOtherMonths > 0) Text(tr('Includes {0} for other months', [inr(f.forOtherMonths)]), style: T.xs(context, color: c.text2)),
            if (f.partPaid.isNotEmpty)
              Text(
                tr('{0} part paid · {1} received, {2} left', [plural(f.partPaid.length, 'bill'), inr(f.partPaid.fold(0.0, (s, p) => s + receivedAmount(p))), inr(leftTotal(f.partPaid))]),
                style: T.xs(context, color: c.text2),
              ),
            const SizedBox(height: 14),
            StackBar(
              height: 12,
              radius: 6,
              segmentRadius: 6,
              track: c.glass,
              parts: [
                (f.paidShare, c.primaryBtn),
                (f.dueShare, const Color(0xFFEFA43A)),
                (f.overdueShare, const Color(0xFFE0574D)),
              ],
            ),
            const SizedBox(height: 14),
            Grid(columns: 2, gap: 8, children: [
              HeroStat(
                onTap: () => HmShell.go(HmShell.payments),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _Dot(color: const Color(0xFFEFA43A), label: tr('Due soon · {0}', [f.dueN])),
                  CountUp(value: f.due, format: (v) => inr(v), style: hmText(20, w: 800, ls: -.01, color: c.text, tabular: true)),
                ]),
              ),
              HeroStat(
                onTap: () => HmShell.go(HmShell.payments),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _Dot(color: const Color(0xFFE0574D), label: tr('Overdue · {0}', [f.odN])),
                  CountUp(value: f.overdue, format: (v) => inr(v), style: hmText(20, w: 800, ls: -.01, color: c.danger, tabular: true)),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            HmButton(label: tr('Record payment'), icon: 'rupee', size: BtnSize.md, block: true, onTap: () => recordPaymentFlow(context)),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Grid(columns: 2, children: [
        FinTile(
          color: c.mint,
          flat: true,
          onTap: () => go(const RoomsScreen()),
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(tr('Occupancy'), style: hmText(13, w: 700, color: c.success))),
              HmIcon('right', size: 16, color: c.text),
            ]),
            ProgressRing(
              pct: o.pct,
              size: 74,
              stroke: 9,
              color: const Color(0xFF3FA36B),
              track: c.glass,
              center: CountUp(value: o.pct, format: (v) => '${v.round()}%', style: hmText(16, w: 700, color: c.text, tabular: true, height: 1.05)),
            ),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: '${o.occ}', style: const TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: tr(' of {0} beds filled', [o.total]), style: TextStyle(color: c.text2)),
              ]),
              style: T.small(context),
            ),
          ],
        ),
        FinTile(
          color: c.butter,
          flat: true,
          onTap: () => go(const RoomsScreen()),
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(tr('Free beds'), style: hmText(13, w: 700, color: c.warning))),
              HmIcon('right', size: 16, color: c.text),
            ]),
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: CountUp(value: o.vac.toDouble(), format: (v) => '${v.round()}', style: hmText(44, w: 900, height: 1, color: c.text, tabular: true)),
            ),
            Text(tr('{0} under repair · {1}', [o.mnt, plural(o.vacRooms, 'room')]), style: T.small(context, color: c.text2)),
          ],
        ),
      ]),
      const SizedBox(height: 10),
      _TenantsTile(
        total: tenants.length,
        staying: tenants.where((t) => tenantStay(t) == 'active').length,
        noBed: tenants.where((t) => tenantStay(t) == 'unassigned').length,
        onTap: () => go(const TenantsScreen()),
      ),
      if (online != null && (online.invite || online.thisMonth != null)) ...[
        const SizedBox(height: 10),
        _OnlinePaymentsTile(month: online.invite && (online.thisMonth?.count ?? 0) == 0 ? null : online.thisMonth, onTap: () => go(const OnlinePaymentsScreen())),
      ],
      SectionHeader(tr('Quick actions')),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.fromLTRB(0, 2, 0, 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < qa.length; i++) ...[
            if (i > 0) const SizedBox(width: 14),
            Pressable(
              onTap: qa[i].$5,
              child: SizedBox(
                width: 72,
                child: Column(children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(color: qa[i].$3, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: HmIcon(qa[i].$1, size: 24, color: qa[i].$4),
                  ),
                  const SizedBox(height: 6),
                  Text(qa[i].$2, textAlign: TextAlign.center, style: hmText(12, w: 700, height: 1.2, color: c.text)),
                ]),
              ),
            ),
          ],
        ]),
      ),
      SectionHeader(tr('Needs attention'), trailing: Text(plural(att.fold<int>(0, (s, a) => s + a.$6), 'item'), style: hmText(13, w: 600, color: c.text2))),
      if (att.isEmpty)
        EmptyCard(kind: 'ok', title: tr('All caught up'), message: tr('Nothing needs your attention right now.'))
      else
        Grid(columns: 2, children: [
          for (var i = 0; i < att.length; i++)
            FadeInUp(
              delay: staggerDelay(i),
              child: FinTile(
                color: att[i].$2,
                flat: true,
                gap: 2,
                onTap: att[i].$7,
                children: [
                  Row(children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: c.glass, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: HmIcon(att[i].$1, size: 18, color: att[i].$3),
                    ),
                    const Spacer(),
                    Text('${att[i].$6}', style: hmText(28, w: 900, color: att[i].$3, tabular: true)),
                  ]),
                  const SizedBox(height: 8),
                  Text(att[i].$4, style: hmText(15, w: 700, color: c.text)),
                  Text(att[i].$5, style: T.xs(context, color: c.text2)),
                ],
              ),
            ),
        ]),
      SectionHeader(tr('Trends'), action: tr('Reports'), onAction: () => go(const ReportsScreen())),
      HmCard(
        radius: 28,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr('Last 6 months'), style: hmText(12, w: 600, color: c.text2)),
                Text(inrS(mon.fold<double>(0, (s, m) => s + m.collected)), style: T.moneyL(context)),
              ]),
            ),
            HmBadge(tr('{0}% paid this month', [f.pct.round()]), tone: Tone.green, icon: 'trendUp'),
          ]),
          const SizedBox(height: 12),
          HmBarChart(
            highlight: 5,
            fmt: (v) => inrS(v),
            data: [for (final m in mon) ChartPoint(kMonths[m.month.month - 1], m.collected, secondary: m.expected)],
          ),
          ChartLegend(items: [(c.primaryBtn, tr('Collected'), false), (c.sunken, tr('Expected'), true)], trailing: tr('Tap a bar')),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            HmBadge(tr('{0} paid', [f.paidN]), tone: Tone.green, height: 26),
            HmBadge(tr('{0} due', [f.dueN]), tone: Tone.amber, height: 26),
            HmBadge(tr('{0} overdue', [f.odN]), tone: Tone.red, height: 26),
          ]),
        ]),
      ),
      SectionHeader(tr('Recent activity'), action: tr('See all'), onAction: () => go(const NotificationsScreen())),
      HmCard(
        radius: 28,
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
        child: notes == null
            ? const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Skeleton(height: 40))
            : notes.isEmpty
                ? Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(tr('No recent activity yet.'), style: T.small(context, color: c.text2)))
                : Timeline(items: [
                    for (final n in notes.take(5))
                      TimelineItem(
                        icon: notificationIcon(n).$1,
                        tone: notificationIcon(n).$2,
                        title: Text(n.title.isNotEmpty ? n.title : n.description),
                        sub: parseDate(n.createdAt) == null ? null : Text(ago(parseDate(n.createdAt)!)),
                        onTap: () => go(const NotificationsScreen()),
                      ),
                  ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 22, 0, 4),
        child: Text(tr('Synced today at {0} · Pull down to refresh', [tfmt(now)]), textAlign: TextAlign.center, style: T.xs(context, color: c.text2)),
      ),
    ]);
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: hmText(12.5, w: 600, color: context.c.text2))),
      ]);
}

/// `homeSkeleton()`.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tr('Loading dashboard'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Row(children: [
          Skeleton(width: 46, height: 46, circle: true),
          SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FractionallySizedBox(widthFactor: .55, child: Skeleton(height: 12)),
              SizedBox(height: 6),
              FractionallySizedBox(widthFactor: .4, child: Skeleton(height: 24)),
            ]),
          ),
          Skeleton(width: 44, height: 44, circle: true),
        ]),
        const SizedBox(height: 12),
        const Align(alignment: Alignment.centerLeft, child: Skeleton(width: 200, height: 34, radius: 999)),
        const SizedBox(height: 12),
        const Skeleton(height: 236, radius: 26),
        const SizedBox(height: 24),
        const FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: .4, child: Skeleton(height: 20)),
        const SizedBox(height: 12),
        const Skeleton(height: 150, radius: 18),
        const SizedBox(height: 12),
        const Grid(columns: 2, children: [Skeleton(height: 110, radius: 18), Skeleton(height: 110, radius: 18)]),
        const SizedBox(height: 12),
        Grid(columns: 3, children: [for (var i = 0; i < 6; i++) const Skeleton(height: 96, radius: 18)]),
      ]),
    );
  }
}

/// `onboardingBody()` — a new hostel with no rooms and no tenants yet.
class _Onboarding extends ConsumerWidget {
  const _Onboarding();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final rooms = ref.watch(roomsProvider).valueOrNull ?? const [];
    final tenants = ref.watch(tenantsProvider).valueOrNull ?? const [];
    final staff = ref.watch(staffProvider).valueOrNull ?? const [];
    final beds = ref.watch(bedsProvider).valueOrNull ?? const [];
    final name = ref.watch(selectedPropertyProvider).valueOrNull?.name ?? tr('your hostel');
    final steps = <(String, bool, String, VoidCallback?)>[
      (tr('Create your hostel'), true, '', null),
      (tr('Add rooms & beds'), rooms.isNotEmpty, tr('Add your first room'), () => createRoomFlow(context)),
      (tr('Add your first tenant'), tenants.isNotEmpty, tr('Takes about a minute'), () => hmPush(context, const AddEditTenantScreen(), form: true)),
      (tr('Add your staff'), staff.isNotEmpty, tr('Warden, cook, security'), () => hmPush(context, const StaffScreen())),
    ];
    final done = steps.where((s) => s.$2).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 16),
      HeroCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          HmBadge(tr('New hostel'), icon: 'sparkle', bg: c.glass, fg: c.primaryInk),
          const SizedBox(height: 12),
          Text(tr('Let’s get {0} running', [name]), style: hmText(24, w: 750, ls: -.02, height: 1.15, color: c.text)),
          const SizedBox(height: 6),
          Text(tr('{0} of {1} steps done', [done, steps.length]), style: T.small(context, color: c.text2)),
          const SizedBox(height: 12),
          ProgressBar(value: done / steps.length, height: 10, track: c.glass),
        ]),
      ),
      SectionHeader(tr('Setup checklist')),
      HmList(children: [
        for (var i = 0; i < steps.length; i++)
          HmListItem(
            leading: steps[i].$2
                ? const HmTile(icon: 'check', tone: Tone.green)
                : HmTile(icon: 'info', tone: Tone.slate, child: Text('${i + 1}', style: hmText(15, w: 700, color: c.text2))),
            titleWidget: Text(
              steps[i].$1,
              style: T.liTitle(context).copyWith(
                decoration: steps[i].$2 ? TextDecoration.lineThrough : null,
                color: steps[i].$2 ? c.text2 : c.text,
              ),
            ),
            subtitle: steps[i].$2 ? null : steps[i].$3,
            chevron: !steps[i].$2,
            onTap: steps[i].$2 ? null : steps[i].$4,
          ),
      ]),
      const SizedBox(height: 16),
      Grid(columns: 2, children: [
        FinTile(children: [
          const HmTile(icon: 'bed', tone: Tone.indigo, size: 36, iconSize: 17),
          Text('${beds.length}', style: T.moneyL(context)),
          Text(rooms.isNotEmpty ? tr('Beds created') : tr('Beds — add rooms first'), style: T.small(context, color: c.text2)),
        ]),
        FinTile(children: [
          const HmTile(icon: 'rupee', tone: Tone.green, size: 36, iconSize: 17),
          Text(inr(0), style: T.moneyL(context)),
          Text(tr('Rent starts with your first tenant'), style: T.small(context, color: c.text2)),
        ]),
      ]),
    ]);
  }
}
