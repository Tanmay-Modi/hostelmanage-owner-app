import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/providers/property_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/fade_in_item.dart';
import '../../../shared/widgets/icon_tile.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/trend_chart.dart';
import '../../beds/screens/beds_screen.dart';
import '../../bookings/screens/booking_requests_screen.dart';
import '../../kyc/screens/kyc_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../payments/screens/payments_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../properties/screens/hostels_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../rooms/screens/rooms_screen.dart';
import '../../search/screens/search_screen.dart';
import '../../tenants/screens/tenants_screen.dart';
import '../widgets/quick_action_card.dart';

class _QuickAction {
  const _QuickAction({required this.icon, required this.label, required this.builder});

  final IconData icon;
  final String label;
  final Widget Function() builder;
}

/// Home tab — greeting + property switcher, this-month hero stats, the most
/// common day-to-day actions, and "needs attention" alerts. Everything else
/// the app used to cram onto this screen now lives in the Operations/More
/// tabs (see `OwnerShell`).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const _quickActions = <_QuickAction>[
    _QuickAction(icon: LucideIcons.users, label: 'Tenants', builder: _tenants),
    _QuickAction(icon: LucideIcons.wallet, label: 'Payments', builder: _payments),
    _QuickAction(icon: LucideIcons.door_closed, label: 'Rooms', builder: _rooms),
    _QuickAction(icon: LucideIcons.bed, label: 'Beds', builder: _beds),
    _QuickAction(icon: LucideIcons.calendar_check, label: 'Bookings', builder: _bookings),
    _QuickAction(icon: LucideIcons.chart_column, label: 'Reports', builder: _reports),
  ];

  static Widget _tenants() => const TenantsScreen();
  static Widget _payments() => const PaymentsScreen();
  static Widget _rooms() => const RoomsScreen();
  static Widget _beds() => const BedsScreen();
  static Widget _bookings() => const BookingRequestsScreen();
  static Widget _reports() => const ReportsScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider).session;
    final propertiesAsync = ref.watch(myPropertiesProvider);
    final unreadAsync = ref.watch(unreadNotificationCountProvider);
    final reportAsync = ref.watch(propertyReportProvider);
    final pendingBookingsAsync = ref.watch(pendingBookingsProvider);
    final moveOutsAsync = ref.watch(moveOutRequestsProvider);
    final kycDocsAsync = ref.watch(kycDocumentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.search),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: unreadAsync.maybeWhen(data: (c) => c > 0, orElse: () => false),
              label: unreadAsync.maybeWhen(data: (c) => Text('$c'), orElse: () => null),
              child: const Icon(LucideIcons.bell),
            ),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const NotificationsScreen()))
                .then((_) => ref.invalidate(unreadNotificationCountProvider)),
          ),
          IconButton(
            icon: const Icon(LucideIcons.circle_user),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () {
          ref.invalidate(propertyReportProvider);
          ref.invalidate(pendingBookingsProvider);
          ref.invalidate(moveOutRequestsProvider);
          ref.invalidate(kycDocumentsProvider);
          return ref.refresh(myPropertiesProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text('Welcome back,', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            Text(session?.name ?? '', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.md),
            propertiesAsync.when(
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
                  child: _PropertySwitcherPill(name: current.name, multiple: properties.length > 1),
                );
              },
              loading: () => const SizedBox(height: 32),
              error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load properties.'))),
            ),
            const SizedBox(height: AppSpacing.md),
            reportAsync.maybeWhen(
              data: (report) => report == null ? const SizedBox.shrink() : _HeroCard(report: report, onViewPayments: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PaymentsScreen()));
              }),
              orElse: () => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.lg),
            reportAsync.maybeWhen(
              data: (report) {
                if (report == null) return const SizedBox.shrink();
                final occupancy = report.occupancy;
                return Row(
                  children: [
                    Expanded(
                      child: FadeInItem(
                        index: 0,
                        child: StatTile(
                          icon: LucideIcons.door_closed,
                          tileColor: TileColor.blue,
                          label: 'Occupancy Rate',
                          value: '${occupancy['occupancy_rate'] ?? 0}%',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FadeInItem(
                        index: 1,
                        child: StatTile(
                          icon: LucideIcons.bed,
                          tileColor: TileColor.green,
                          label: 'Occupied Beds',
                          value: '${occupancy['occupied_beds'] ?? 0}/${occupancy['total_beds'] ?? 0}',
                        ),
                      ),
                    ),
                  ],
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1,
              children: [
                for (final (i, action) in _quickActions.indexed)
                  FadeInItem(
                    index: i,
                    child: QuickActionCard(
                      icon: action.icon,
                      label: action.label,
                      accent: AppColors.primary,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => action.builder())),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Needs Attention', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.3,
              children: [
                reportAsync.maybeWhen(
                  data: (report) => StatTile(
                    icon: LucideIcons.triangle_exclamation_point,
                    valueColor: AppColors.danger,
                    label: 'Open Complaints',
                    value: '${report?.complaints['pending'] ?? 0}',
                  ),
                  orElse: () => const StatTile(icon: LucideIcons.triangle_exclamation_point, valueColor: AppColors.danger, label: 'Open Complaints', value: '—'),
                ),
                pendingBookingsAsync.maybeWhen(
                  data: (list) => StatTile(
                    icon: LucideIcons.calendar_clock,
                    valueColor: AppColors.warning,
                    label: 'Bookings Pending',
                    value: '${list.length}',
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BookingRequestsScreen())),
                  ),
                  orElse: () => const StatTile(icon: LucideIcons.calendar_clock, valueColor: AppColors.warning, label: 'Bookings Pending', value: '—'),
                ),
                kycDocsAsync.maybeWhen(
                  data: (list) => StatTile(
                    icon: LucideIcons.file_check,
                    valueColor: AppColors.info,
                    label: 'KYC Pending',
                    value: '${list.where((d) => d.overallStatus != 'verified').length}',
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KycScreen())),
                  ),
                  orElse: () => const StatTile(icon: LucideIcons.file_check, valueColor: AppColors.info, label: 'KYC Pending', value: '—'),
                ),
                moveOutsAsync.maybeWhen(
                  data: (list) => StatTile(
                    icon: LucideIcons.door_open,
                    valueColor: AppColors.textSecondary,
                    label: 'On Notice',
                    value: '${list.length}',
                  ),
                  orElse: () => const StatTile(icon: LucideIcons.door_open, valueColor: AppColors.textSecondary, label: 'On Notice', value: '—'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const _TrendChartSection(),
          ],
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.building, size: 16, color: AppColors.primaryDark),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          if (multiple) ...[
            const SizedBox(width: 4),
            const Icon(LucideIcons.chevron_down, size: 16, color: AppColors.primaryDark),
          ],
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.report, required this.onViewPayments});

  final dynamic report;
  final VoidCallback onViewPayments;

  @override
  Widget build(BuildContext context) {
    final revenue = report.revenue as Map;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.peach, AppColors.peach2],
        ),
        boxShadow: AppShadows.raised,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('This Month\'s Rent Collected', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            '₹${revenue['rent_collected'] ?? 0}',
            style: kTabularNums.copyWith(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _HeroSubStat(label: 'Pending', value: '₹${revenue['pending_rent'] ?? 0}'),
              ),
              Expanded(
                child: _HeroSubStat(label: 'Expected', value: '₹${revenue['expected_rent'] ?? 0}'),
              ),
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
  const _HeroSubStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
        Text(value, style: kTabularNums.copyWith(fontSize: 16, fontWeight: FontWeight.w800)),
      ],
    );
  }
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

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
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
                          _LegendDot(color: AppColors.primary, label: 'Revenue'),
                          const SizedBox(width: AppSpacing.md),
                          _LegendDot(color: AppColors.textTertiary, label: 'Expense'),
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
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
