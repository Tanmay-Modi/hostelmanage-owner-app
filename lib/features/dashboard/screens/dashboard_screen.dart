import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/providers/property_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/payment.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/avatar_circle.dart';
import '../../../shared/widgets/fade_in_item.dart';
import '../../../shared/widgets/icon_tile.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../../../shared/widgets/trend_chart.dart';
import '../../beds/screens/beds_screen.dart';
import '../../complaints/screens/complaints_screen.dart';
import '../../gate_pass/screens/gate_passes_screen.dart';
import '../../kyc/screens/kyc_screen.dart';
import '../../move_out/screens/move_outs_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../payments/screens/payments_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../properties/screens/hostels_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../rooms/screens/room_form_dialog.dart';
import '../../search/screens/search_screen.dart';
import '../../tenants/screens/add_edit_tenant_screen.dart';

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

class _QuickAction {
  const _QuickAction({required this.icon, required this.tileColor, required this.label, required this.onTap});

  final IconData icon;
  final TileColor tileColor;
  final String label;
  final VoidCallback onTap;
}

class _AttentionItem {
  const _AttentionItem({required this.icon, required this.tileColor, required this.label, required this.sublabel, required this.count, this.onTap});

  final IconData icon;
  final TileColor tileColor;
  final String label;
  final String sublabel;
  final int count;
  final VoidCallback? onTap;
}

/// Home tab — greeting + property switcher, this-month hero stats, the most
/// common day-to-day actions, and "needs attention" alerts. Everything else
/// the app used to cram onto this screen now lives in the Operations/More
/// tabs (see `OwnerShell`).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider).session;
    final propertiesAsync = ref.watch(myPropertiesProvider);
    final unreadAsync = ref.watch(unreadNotificationCountProvider);
    final reportAsync = ref.watch(propertyReportProvider);
    final paymentsAsync = ref.watch(paymentsProvider);
    final bedsAsync = ref.watch(bedsProvider);
    final kycDocsAsync = ref.watch(kycDocumentsProvider);
    final complaintsAsync = ref.watch(complaintsProvider);
    final gatePassesAsync = ref.watch(gatePassesProvider);
    final moveOutsAsync = ref.watch(moveOutRequestsProvider);

    final payments = paymentsAsync.maybeWhen(data: (l) => l, orElse: () => const <Payment>[]);
    final overdue = payments.where((p) => p.status == 'overdue').toList();
    final overdueAmount = overdue.fold<double>(0, (s, p) => s + p.amount);
    final beds = bedsAsync.maybeWhen(data: (l) => l, orElse: () => const <Bed>[]);

    final now = DateTime.now();
    final colors = context.colors;
    final greeting = now.hour < 12 ? 'Good morning' : now.hour < 17 ? 'Good afternoon' : 'Good evening';
    const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dateLabel = '${weekdayNames[now.weekday - 1]}, ${now.day} ${_monthNames[now.month - 1].substring(0, 3)}';

    return AppScaffold(
      title: 'Home',
      onRefresh: () {
        ref.invalidate(propertyReportProvider);
        ref.invalidate(paymentsProvider);
        ref.invalidate(bedsProvider);
        ref.invalidate(kycDocumentsProvider);
        ref.invalidate(complaintsProvider);
        ref.invalidate(gatePassesProvider);
        ref.invalidate(moveOutRequestsProvider);
        return ref.refresh(myPropertiesProvider.future);
      },
      largeTitle: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
                  child: AvatarCircle(name: session?.name ?? '', size: 46),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$greeting,', style: TextStyle(color: colors.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
                      Text(
                        session?.name ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
                _HeaderIconButton(
                  icon: LucideIcons.search,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchScreen())),
                ),
                const SizedBox(width: AppSpacing.sm),
                _HeaderIconButton(
                  icon: LucideIcons.bell,
                  badgeCount: unreadAsync.maybeWhen(data: (c) => c, orElse: () => 0),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const NotificationsScreen()))
                      .then((_) => ref.invalidate(unreadNotificationCountProvider)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: propertiesAsync.when(
                    data: (properties) {
                      if (properties.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                          child: Center(child: Text('No properties found for your account yet.')),
                        );
                      }
                      final activeId = ref.watch(activePropertyControllerProvider);
                      final current = properties.firstWhere((p) => p.id == activeId, orElse: () => properties.first);

                      return GestureDetector(
                        onTap: properties.length > 1
                            ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HostelsScreen()))
                            : null,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _PropertySwitcherPill(name: current.name, multiple: properties.length > 1),
                        ),
                      );
                    },
                    loading: () => const SizedBox(height: 32),
                    error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load properties.'))),
                  ),
                ),
                Text(dateLabel, style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                reportAsync.maybeWhen(
                  data: (report) => report == null
                      ? const SizedBox.shrink()
                      : _HeroCard(
                          monthName: _monthNames[now.month - 1],
                          day: now.day,
                          daysInMonth: DateTime(now.year, now.month + 1, 0).day,
                          revenue: report.revenue,
                          overdueCount: overdue.length,
                          overdueAmount: overdueAmount,
                          onViewPayments: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PaymentsScreen())),
                        ),
                  orElse: () => const SizedBox.shrink(),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _TintedStatTile(
                        background: colors.mint,
                        accent: colors.success,
                        label: 'Occupancy',
                        value: beds.isEmpty ? '—' : '${(beds.where((b) => b.status == 'occupied').length / beds.length * 100).round()}%',
                        sublabel: '${beds.where((b) => b.status == 'occupied').length} of ${beds.length} beds filled',
                        ringPercent: beds.isEmpty ? null : beds.where((b) => b.status == 'occupied').length / beds.length,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BedsScreen())),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _TintedStatTile(
                        background: colors.butter,
                        accent: colors.warning,
                        label: 'Free Beds',
                        value: '${beds.where((b) => b.status == 'available').length}',
                        sublabel:
                            '${beds.where((b) => b.status == 'maintenance').length} under repair · '
                            '${beds.where((b) => b.status == 'available').map((b) => b.roomId).toSet().length} rooms',
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BedsScreen())),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                _buildQuickActions(context, ref),
                const SizedBox(height: AppSpacing.lg),
                _buildNeedsAttention(context, reportAsync, overdue, overdueAmount, kycDocsAsync, complaintsAsync, gatePassesAsync, moveOutsAsync),
                const SizedBox(height: AppSpacing.lg),
                const _TrendChartSection(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addRoom(BuildContext context, WidgetRef ref) async {
    final result = await showRoomFormDialog(context);
    if (result == null) return;

    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null) return;
      await ref.read(roomRepositoryProvider).create(
            propertyId: propertyId,
            roomNumber: result.roomNumber,
            type: result.type,
            monthlyRent: result.monthlyRent,
            securityDeposit: result.securityDeposit,
            floor: result.floor,
            description: result.description,
            isAc: result.isAc,
          );
      ref.invalidate(roomsProvider);
      if (context.mounted) {
        AppToast.show(context, 'Room added.', kind: ToastKind.success);
      }
    } on Exception catch (e) {
      if (context.mounted) {
        AppToast.show(context, friendlyErrorMessage(e, 'Could not add the room.'), kind: ToastKind.error);
      }
    }
  }

  Widget _buildQuickActions(BuildContext context, WidgetRef ref) {
    final actions = <_QuickAction>[
      _QuickAction(
        icon: LucideIcons.user_plus,
        tileColor: TileColor.indigo,
        label: 'Add Tenant',
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddEditTenantScreen())),
      ),
      _QuickAction(
        icon: LucideIcons.wallet,
        tileColor: TileColor.green,
        label: 'Payments',
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PaymentsScreen())),
      ),
      _QuickAction(
        icon: LucideIcons.qr_code,
        tileColor: TileColor.violet,
        label: 'Gate Pass',
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GatePassesScreen())),
      ),
      _QuickAction(
        icon: LucideIcons.door_closed,
        tileColor: TileColor.blue,
        label: 'Add Room',
        onTap: () => _addRoom(context, ref),
      ),
      _QuickAction(
        icon: LucideIcons.chart_column,
        tileColor: TileColor.teal,
        label: 'Reports',
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportsScreen())),
      ),
    ];

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, i) {
          final action = actions[i];
          return FadeInItem(
            index: i,
            child: SizedBox(
              width: 72,
              child: InkWell(
                onTap: action.onTap,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTile(icon: action.icon, tileColor: action.tileColor, size: 56),
                    const SizedBox(height: 6),
                    Text(action.label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNeedsAttention(
    BuildContext context,
    AsyncValue reportAsync,
    List<Payment> overdue,
    double overdueAmount,
    AsyncValue kycDocsAsync,
    AsyncValue complaintsAsync,
    AsyncValue gatePassesAsync,
    AsyncValue moveOutsAsync,
  ) {
    final nextMoveOut = moveOutsAsync.maybeWhen(
      data: (l) {
        final dates = l.map((m) => m.requestedDate).whereType<String>().map(DateTime.tryParse).whereType<DateTime>().toList()..sort();
        return dates.isEmpty ? null : dates.first;
      },
      orElse: () => null,
    );

    final items = <_AttentionItem>[
      _AttentionItem(
        icon: LucideIcons.triangle_exclamation_point,
        tileColor: TileColor.red,
        label: 'Overdue Rent',
        sublabel: '₹${overdueAmount.toStringAsFixed(0)} to collect',
        count: overdue.length,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PaymentsScreen())),
      ),
      _AttentionItem(
        icon: LucideIcons.file_check,
        tileColor: TileColor.amber,
        label: 'KYC to Verify',
        sublabel: 'New uploads',
        count: kycDocsAsync.maybeWhen(data: (l) => l.where((d) => d.overallStatus != 'verified').length, orElse: () => 0),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KycScreen())),
      ),
      _AttentionItem(
        icon: LucideIcons.wrench,
        tileColor: TileColor.blue,
        label: 'Complaints',
        sublabel: 'Needs review',
        count: complaintsAsync.maybeWhen(data: (l) => l.where((c) => c.status == 'open' || c.status == 'pending').length, orElse: () => 0),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ComplaintsScreen())),
      ),
      _AttentionItem(
        icon: LucideIcons.qr_code,
        tileColor: TileColor.violet,
        label: 'Gate Passes',
        sublabel: 'Waiting for you',
        count: gatePassesAsync.maybeWhen(data: (l) => l.where((g) => g.status == 'pending').length, orElse: () => 0),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GatePassesScreen())),
      ),
      _AttentionItem(
        icon: LucideIcons.log_out,
        tileColor: TileColor.indigo,
        label: 'Check-outs',
        sublabel: nextMoveOut == null ? 'Upcoming' : 'Next ${nextMoveOut.day} ${_monthNames[nextMoveOut.month - 1].substring(0, 3)}',
        count: moveOutsAsync.maybeWhen(data: (l) => l.length, orElse: () => 0),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MoveOutsScreen())),
      ),
    ].where((a) => a.count > 0).toList();

    if (items.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Needs Attention', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: context.colors.surface, borderRadius: BorderRadius.circular(AppRadius.lg), boxShadow: context.shadows.card),
            child: const Row(
              children: [
                IconTile(icon: LucideIcons.circle_check, tileColor: TileColor.green),
                SizedBox(width: AppSpacing.sm),
                Expanded(child: Text('All caught up! Nothing needs your attention right now.')),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Needs Attention', style: Theme.of(context).textTheme.titleMedium),
            Text('${items.fold<int>(0, (s, a) => s + a.count)} items', style: TextStyle(color: context.colors.textSecondary, fontSize: 12)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: AppSpacing.sm,
          mainAxisSpacing: AppSpacing.sm,
          childAspectRatio: 1.15,
          children: [
            for (final item in items)
              _AttentionTile(item: item),
          ],
        ),
      ],
    );
  }
}

/// `.icon-btn.filled` — 44px circular icon button with a soft card
/// background, used for the Home header's search/notification actions.
class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({required this.icon, required this.onTap, this.badgeCount = 0});

  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: colors.surface, shape: BoxShape.circle, boxShadow: context.shadows.card),
        child: Badge(
          isLabelVisible: badgeCount > 0,
          label: Text('$badgeCount'),
          child: Icon(icon, size: 20, color: colors.textPrimary),
        ),
      ),
    );
  }
}

class _PropertySwitcherPill extends StatelessWidget {
  const _PropertySwitcherPill({required this.name, required this.multiple});

  final String name;
  final bool multiple;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: colors.primarySoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.building, size: 16, color: colors.primaryDark),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.primaryDark, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          if (multiple) ...[
            const SizedBox(width: 4),
            Icon(LucideIcons.chevron_down, size: 16, color: colors.primaryDark),
          ],
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.monthName,
    required this.day,
    required this.daysInMonth,
    required this.revenue,
    required this.overdueCount,
    required this.overdueAmount,
    required this.onViewPayments,
  });

  final String monthName;
  final int day;
  final int daysInMonth;
  final Map<String, dynamic> revenue;
  final int overdueCount;
  final double overdueAmount;
  final VoidCallback onViewPayments;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final collected = (revenue['rent_collected'] as num?)?.toDouble() ?? 0;
    final expected = (revenue['expected_rent'] as num?)?.toDouble() ?? 0;
    final pending = (revenue['pending_rent'] as num?)?.toDouble() ?? 0;
    final pendingNotOverdue = (pending - overdueAmount).clamp(0, double.infinity);
    final pct = expected > 0 ? (collected / expected * 100) : 0.0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.peach, colors.peach2],
        ),
        boxShadow: context.shadows.raised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$monthName rent', style: TextStyle(color: colors.primaryDark, fontWeight: FontWeight.w800, fontSize: 15)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: Text('Day $day of $daysInMonth', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: colors.primaryDark)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Collected so far', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
          Text(
            '₹${collected.toStringAsFixed(0)}',
            style: kTabularNums.copyWith(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.5),
          ),
          if (expected > 0)
            Text(
              'of ₹${expected.toStringAsFixed(0)} expected · ${pct.round()}%',
              style: TextStyle(color: colors.textSecondary, fontSize: 13),
            ),
          const SizedBox(height: AppSpacing.md),
          if (expected > 0)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 12,
                child: Row(
                  children: [
                    Expanded(flex: (collected / expected * 1000).round().clamp(0, 1000), child: Container(color: colors.primaryBtn)),
                    Expanded(flex: (pendingNotOverdue / expected * 1000).round().clamp(0, 1000), child: Container(color: colors.warning)),
                    Expanded(flex: (overdueAmount / expected * 1000).round().clamp(0, 1000), child: Container(color: colors.danger)),
                    Expanded(
                      flex: (1000 - (collected / expected * 1000).round() - (pendingNotOverdue / expected * 1000).round() - (overdueAmount / expected * 1000).round())
                          .clamp(0, 1000),
                      child: Container(color: Colors.white.withValues(alpha: 0.4)),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: _HeroSubStat(label: 'Due Soon', value: '₹${pendingNotOverdue.toStringAsFixed(0)}', color: colors.warning)),
              Expanded(child: _HeroSubStat(label: 'Overdue ($overdueCount)', value: '₹${overdueAmount.toStringAsFixed(0)}', color: colors.danger)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: onViewPayments, child: const Text('View Payments')),
          ),
        ],
      ),
    );
  }
}

class _HeroSubStat extends StatelessWidget {
  const _HeroSubStat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: context.colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        Text(value, style: kTabularNums.copyWith(fontSize: 16, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _TintedStatTile extends StatelessWidget {
  const _TintedStatTile({
    required this.background,
    required this.accent,
    required this.label,
    required this.value,
    required this.sublabel,
    this.ringPercent,
    this.onTap,
  });

  final Color background;
  final Color accent;
  final String label;
  final String value;
  final String sublabel;

  /// 0..1 — when set, renders a donut progress ring instead of a plain
  /// [value] figure (matches the prototype's Occupancy tile).
  final double? ringPercent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 13)),
                Icon(LucideIcons.chevron_right, size: 16, color: accent),
              ],
            ),
            const SizedBox(height: 6),
            if (ringPercent != null)
              _ProgressRing(percent: ringPercent!, color: accent, trackColor: colors.surface.withValues(alpha: 0.5), size: 74)
            else
              Text(value, style: kTabularNums.copyWith(fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(sublabel, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

/// `.ring` — donut progress indicator, 12 o'clock start, clockwise sweep.
class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.percent, required this.color, required this.trackColor, this.size = 74, this.strokeWidth = 9});

  final double percent;
  final Color color;
  final Color trackColor;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(percent: percent.clamp(0, 1), color: color, trackColor: trackColor, strokeWidth: strokeWidth),
        child: Center(
          child: Text('${(percent * 100).round()}%', style: kTabularNums.copyWith(fontSize: 16, fontWeight: FontWeight.w900)),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.percent, required this.color, required this.trackColor, required this.strokeWidth});

  final double percent;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    if (percent <= 0) return;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, 2 * math.pi * percent, false, fg);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.percent != percent || oldDelegate.color != color || oldDelegate.trackColor != trackColor;
}

class _AttentionTile extends StatelessWidget {
  const _AttentionTile({required this.item});

  final _AttentionItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = _attentionPalette(context, item.tileColor);
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(color: palette.$1, borderRadius: BorderRadius.circular(AppRadius.lg)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: colors.glass, shape: BoxShape.circle),
                  child: Icon(item.icon, size: 18, color: palette.$2),
                ),
                Text('${item.count}', style: kTabularNums.copyWith(fontSize: 26, fontWeight: FontWeight.w900, color: palette.$2)),
              ],
            ),
            const SizedBox(height: 8),
            Text(item.label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: colors.textPrimary)),
            Text(item.sublabel, style: TextStyle(fontSize: 11.5, color: colors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

(Color, Color) _attentionPalette(BuildContext context, TileColor tileColor) {
  final colors = context.colors;
  return switch (tileColor) {
    TileColor.red => (colors.blush, colors.danger),
    TileColor.amber => (colors.butter, colors.warning),
    TileColor.blue => (colors.sky, colors.blue),
    TileColor.violet => (colors.lilac, colors.violet),
    TileColor.indigo => (colors.peach, colors.primaryDark),
    TileColor.green => (colors.mint, colors.success),
    TileColor.slate => (colors.sunken, colors.textSecondary),
    _ => (colors.sunken, colors.textSecondary),
  };
}

/// Dashboard's "Rent collected / Occupancy" chart — a segmented toggle
/// between a revenue-vs-expense bar chart and an occupancy-trend line
/// chart, both over the trailing 6 months of real report data.
class _TrendChartSection extends ConsumerStatefulWidget {
  const _TrendChartSection();

  @override
  ConsumerState<_TrendChartSection> createState() => _TrendChartSectionState();
}

class _TrendChartSectionState extends ConsumerState<_TrendChartSection> {
  String _mode = 'revenue';

  @override
  Widget build(BuildContext context) {
    final chartsAsync = ref.watch(propertyChartsReportProvider);
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Trends', style: Theme.of(context).textTheme.titleMedium),
            TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReportsScreen())),
              child: const Text('Reports'),
            ),
          ],
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: context.shadows.card,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedControl(
                  options: const [
                    SegmentedOption(label: 'Rent Collected', value: 'revenue'),
                    SegmentedOption(label: 'Occupancy', value: 'occupancy'),
                  ],
                  selected: _mode,
                  onChanged: (v) => setState(() => _mode = v),
                ),
                const SizedBox(height: AppSpacing.md),
                chartsAsync.maybeWhen(
                  data: (report) {
                    if (report == null) return const SizedBox.shrink();
                    final charts = report.charts;

                    if (_mode == 'revenue') {
                      final buckets = ((charts['revenue_vs_expense'] as List?) ?? [])
                          .map((e) => ChartBucket(
                                label: (e['label'] as String?) ?? '',
                                primary: (e['revenue'] as num?)?.toDouble() ?? 0,
                                secondary: (e['expense'] as num?)?.toDouble() ?? 0,
                              ))
                          .toList();
                      final max = (charts['revenue_vs_expense_max'] as num?)?.toDouble() ?? 0;
                      if (buckets.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RevenueExpenseBarChart(buckets: buckets, maxValue: max),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              _LegendDot(color: colors.primary, label: 'Revenue'),
                              const SizedBox(width: AppSpacing.md),
                              _LegendDot(color: colors.textTertiary, label: 'Expense'),
                            ],
                          ),
                        ],
                      );
                    }

                    final buckets = ((charts['occupancy_trend'] as List?) ?? [])
                        .map((e) => ChartBucket(label: (e['label'] as String?) ?? '', primary: (e['occupied'] as num?)?.toDouble() ?? 0))
                        .toList();
                    final max = (charts['occupancy_trend_max'] as num?)?.toDouble() ?? 0;
                    if (buckets.isEmpty) return const SizedBox.shrink();
                    return TrendLineChart(buckets: buckets, maxValue: max);
                  },
                  orElse: () => const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: context.colors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
