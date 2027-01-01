import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/food_menu_item.dart';
import '../../../shared/ui/ui.dart';
import '../../beds/screens/beds_screen.dart';
import '../../complaints/screens/complaints_screen.dart';
import '../../complaints/widgets/complaint_ui.dart';
import '../../food_menu/screens/food_menu_screen.dart';
import '../../gate_pass/screens/gate_passes_screen.dart';
import '../../gate_pass/widgets/gate_pass_ui.dart';
import '../../kyc/screens/kyc_screen.dart';
import '../../staff/screens/staff_screen.dart';
import '../../../core/l10n/l10n.dart';

/// Meal rows of the prototype's `MEALS` table (name, icon, tone). Serving
/// times are not stored by the backend, so they are not shown.
List<(String, String, String, Tone)> get kMeals => <(String, String, String, Tone)>[
  ('breakfast', tr('Breakfast'), 'coffee', Tone.amber),
  ('lunch', tr('Lunch'), 'sun', Tone.green),
  ('snacks', tr('Evening snacks'), 'food', Tone.violet),
  ('dinner', tr('Dinner'), 'moon', Tone.indigo),
];

const _shortDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// Items served today for a meal (`daysOfWeek` holds `Mon`…`Sun`).
List<FoodMenuItem> todaysItems(List<FoodMenuItem> all, String meal, {DateTime? day}) {
  final d = _shortDays[(day ?? DateTime.now()).weekday - 1].toLowerCase();
  return all
      .where((m) => m.mealType.toLowerCase() == meal)
      .where((m) => m.status != 'inactive')
      .where((m) => m.daysOfWeek.isEmpty || m.daysOfWeek.any((x) => x.toLowerCase().startsWith(d)))
      .toList();
}

/// Prototype `SCREENS.ops`.
class OperationsScreen extends ConsumerWidget {
  const OperationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final gpAsync = ref.watch(gatePassesProvider);
    final csAsync = ref.watch(complaintsProvider);
    final menu = ref.watch(foodMenuProvider).valueOrNull;
    final staff = ref.watch(staffProvider).valueOrNull;
    final kyc = ref.watch(kycDocumentsProvider).valueOrNull;
    final beds = ref.watch(bedsProvider).valueOrNull;

    final gp = (gpAsync.valueOrNull ?? const []).where((g) => g.status == 'pending').toList();
    final cs = (csAsync.valueOrNull ?? const []).where(complaintIsActive).toList()
      ..sort((a, b) => (parseDate(b.createdAt) ?? DateTime(0)).compareTo(parseDate(a.createdAt) ?? DateTime(0)));
    final now = DateTime.now();
    final hr = now.hour;
    final next = kMeals.firstWhere((m) => ({'breakfast': 9, 'lunch': 14, 'snacks': 18, 'dinner': 22})[m.$1]! > hr, orElse: () => kMeals[3]);
    final nextCount = menu == null ? null : todaysItems(menu, next.$1).length;
    final activeStaff = staff?.where((s) => s.status == 'active').length;

    Widget tile(String icon, Tone tone, String n, String label, VoidCallback onTap) => FinTile(
          onTap: onTap,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              HmTile(icon: icon, tone: tone, size: 36, iconSize: 17),
              HmIcon('right', size: 16, color: c.text),
            ]),
            const SizedBox(height: 4),
            Text(n, style: T.moneyL(context)),
            Text(label, style: T.small(context, color: c.text2)),
          ],
        );
    void go(Widget w) => hmPush(context, w);

    return HmScreen(
      title: tr('Operations'),
      subtitle: Text(tr('Today · {0}, {1}', [kDays[now.weekday - 1], dfmt(now)])),
      onRefresh: () async {
        ref.invalidate(gatePassesProvider);
        ref.invalidate(complaintsProvider);
        ref.invalidate(foodMenuProvider);
        ref.invalidate(staffProvider);
        await Future.wait([ref.read(gatePassesProvider.future), ref.read(complaintsProvider.future)]);
      },
      children: [
        Grid(columns: 2, children: [
          tile('qr', Tone.violet, gpAsync.hasValue ? '${gp.length}' : '–', tr('Gate passes waiting'), () => go(const GatePassesScreen())),
          tile('wrench', Tone.blue, csAsync.hasValue ? '${cs.length}' : '–', tr('Open complaints'), () => go(const ComplaintsScreen())),
          tile('food', Tone.amber, nextCount == null ? '–' : '$nextCount', tr('Dishes for {0}', [next.$2.toLowerCase()]), () => go(const FoodMenuScreen())),
          tile('briefcase', Tone.teal, staff == null ? '–' : '$activeStaff/${staff.length}', tr('Staff active'), () => go(const StaffScreen())),
        ]),
        SectionHeader(tr('Gate pass requests'), action: tr('See all'), onAction: () => go(const GatePassesScreen())),
        if (!gpAsync.hasValue && gpAsync.isLoading)
          const SkeletonList(rows: 2, header: false)
        else if (gpAsync.hasError && !gpAsync.hasValue)
          ErrorCard(what: 'gate passes', onRetry: () => ref.invalidate(gatePassesProvider))
        else if (gp.isEmpty)
          EmptyCard(kind: 'ok', title: tr('No pending requests'), message: tr('New gate pass requests from tenants show up here.'))
        else
          Column(children: [
            for (var i = 0; i < gp.length; i++) ...[if (i > 0) const SizedBox(height: 10), GatePassCard(gp: gp[i])],
          ]),
        SectionHeader(tr('Complaints'), action: tr('See all'), onAction: () => go(const ComplaintsScreen())),
        if (!csAsync.hasValue && csAsync.isLoading)
          const SkeletonList(rows: 3, header: false)
        else if (cs.isEmpty)
          EmptyCard(kind: 'ok', title: tr('No complaints'), message: tr('Nothing to fix right now — nice!'))
        else
          HmList(children: [for (final x in cs.take(3)) ComplaintRow(complaint: x)]),
        SectionHeader(tr('Today’s menu'), action: tr('Weekly menu'), onAction: () => go(const FoodMenuScreen())),
        HmList(children: [
          for (final m in kMeals)
            HmListItem(
              compact: true,
              leading: HmTile(icon: m.$3, tone: m.$4, size: 36, iconSize: 17),
              title: m.$2,
              subtitleWidget: Text(
                menu == null ? '…' : (todaysItems(menu, m.$1).map((x) => x.itemName).join(', ').ifEmpty(tr('Not set'))),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.liSub(context),
              ),
              onTap: () => go(const FoodMenuScreen()),
            ),
        ]),
        SectionHeader(tr('More tools')),
        HmList(children: [
          HmListItem(
            leading: const HmTile(icon: 'idcard', tone: Tone.amber, iconSize: 19),
            title: tr('KYC documents'),
            subtitle: kyc == null ? null : tr('{0} pending verification', [kyc.where((k) => k.overallStatus == 'pending' || k.overallStatus == 'submitted').length]),
            chevron: true,
            onTap: () => go(const KycScreen()),
          ),
          HmListItem(
            leading: const HmTile(icon: 'door', tone: Tone.blue, iconSize: 19),
            title: tr('Rooms & beds'),
            subtitle: beds == null ? null : tr('{0} beds available', [beds.where((b) => b.status == 'available').length]),
            chevron: true,
            onTap: () => go(const BedsScreen()),
          ),
          HmListItem(
            leading: const HmTile(icon: 'briefcase', tone: Tone.teal, iconSize: 19),
            title: tr('Staff'),
            subtitle: staff == null ? null : plural(staff.length, 'member'),
            chevron: true,
            onTap: () => go(const StaffScreen()),
          ),
        ]),
      ],
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
