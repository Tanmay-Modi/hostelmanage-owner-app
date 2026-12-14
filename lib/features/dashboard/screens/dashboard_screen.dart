import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/property.dart';
import '../../ac_meters/screens/ac_meters_screen.dart';
import '../../attendance/screens/attendance_screen.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../beds/screens/beds_screen.dart';
import '../../book_visit/screens/book_visits_screen.dart';
import '../../bookings/screens/booking_requests_screen.dart';
import '../../complaints/screens/complaints_screen.dart';
import '../../deposits/screens/deposits_screen.dart';
import '../../floors/screens/floors_screen.dart';
import '../../food_menu/screens/food_menu_screen.dart';
import '../../search/screens/search_screen.dart';
import '../../gallery/screens/gallery_screen.dart';
import '../../gate_pass/screens/gate_passes_screen.dart';
import '../../hostel_rules/screens/hostel_rules_screen.dart';
import '../../invoices/screens/invoices_screen.dart';
import '../../leave_balances/screens/leave_balances_screen.dart';
import '../../kyc/screens/kyc_screen.dart';
import '../../leave/screens/leave_requests_screen.dart';
import '../../move_out/screens/move_outs_screen.dart';
import '../../notices/screens/notices_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../payment_verification/screens/payment_verifications_screen.dart';
import '../../payments/screens/payments_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../reviews/screens/reviews_screen.dart';
import '../../room_transfer/screens/room_transfer_requests_screen.dart';
import '../../rooms/screens/rooms_screen.dart';
import '../../staff/screens/staff_screen.dart';
import '../../subscription/screens/subscription_screen.dart';
import '../../support_tickets/screens/support_tickets_screen.dart';
import '../../tenants/screens/tenants_screen.dart';
import '../../visitor_requests/screens/visitor_requests_screen.dart';
import '../../../shared/widgets/fade_in_item.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../widgets/quick_action_card.dart';
import '../../../shared/utils/error_message.dart';

class _QuickAction {
  const _QuickAction({required this.icon, required this.label, required this.builder});

  final IconData icon;
  final String label;
  final Widget Function() builder;
}

class _Group {
  const _Group(this.accent, this.actions);

  final Color accent;
  final List<_QuickAction> actions;
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const _groups = <String, _Group>{
    'Tenant Management': _Group(AppColors.primary, [
      _QuickAction(icon: Icons.people_outline, label: 'Tenants', builder: _tenants),
      _QuickAction(icon: Icons.meeting_room_outlined, label: 'Rooms', builder: _rooms),
      _QuickAction(icon: Icons.badge_outlined, label: 'KYC Documents', builder: _kyc),
      _QuickAction(icon: Icons.bed_outlined, label: 'Beds', builder: _beds),
      _QuickAction(icon: Icons.ac_unit_outlined, label: 'AC Meters', builder: _acMeters),
      _QuickAction(icon: Icons.restaurant_menu_outlined, label: 'Food Menu', builder: _foodMenu),
      _QuickAction(icon: Icons.star_outline, label: 'Reviews', builder: _reviews),
    ]),
    'Finance': _Group(AppColors.success, [
      _QuickAction(icon: Icons.payments_outlined, label: 'Payments', builder: _payments),
      _QuickAction(icon: Icons.receipt_long_outlined, label: 'Invoices', builder: _invoices),
      _QuickAction(icon: Icons.verified_outlined, label: 'Verify Payments', builder: _paymentVerifications),
      _QuickAction(icon: Icons.savings_outlined, label: 'Deposits', builder: _deposits),
    ]),
    'Requests & Approvals': _Group(AppColors.warning, [
      _QuickAction(icon: Icons.qr_code_outlined, label: 'Gate Pass', builder: _gatePass),
      _QuickAction(icon: Icons.report_problem_outlined, label: 'Complaints', builder: _complaints),
      _QuickAction(icon: Icons.logout_outlined, label: 'Move-Out', builder: _moveOut),
      _QuickAction(icon: Icons.how_to_reg_outlined, label: 'Visitor Requests', builder: _visitors),
      _QuickAction(icon: Icons.swap_horiz, label: 'Room Transfer', builder: _roomTransfer),
      _QuickAction(icon: Icons.event_available_outlined, label: 'Bookings', builder: _bookings),
      _QuickAction(icon: Icons.event_busy_outlined, label: 'Leave Requests', builder: _leaveRequests),
      _QuickAction(icon: Icons.event_outlined, label: 'Visit Bookings', builder: _bookVisits),
    ]),
    'Property': _Group(AppColors.info, [
      _QuickAction(icon: Icons.layers_outlined, label: 'Floors', builder: _floors),
      _QuickAction(icon: Icons.calendar_month_outlined, label: 'Calendar', builder: _calendar),
      _QuickAction(icon: Icons.photo_library_outlined, label: 'Gallery', builder: _gallery),
      _QuickAction(icon: Icons.rule_outlined, label: 'Hostel Rules', builder: _hostelRules),
      _QuickAction(icon: Icons.bar_chart_outlined, label: 'Reports', builder: _reports),
      _QuickAction(icon: Icons.campaign_outlined, label: 'Notices', builder: _notices),
      _QuickAction(icon: Icons.support_agent_outlined, label: 'Support Tickets', builder: _supportTickets),
      _QuickAction(icon: Icons.badge_outlined, label: 'Staff', builder: _staff),
      _QuickAction(icon: Icons.event_available_outlined, label: 'Attendance', builder: _attendance),
      _QuickAction(icon: Icons.event_busy_outlined, label: 'Leave Balances', builder: _leaveBalances),
      _QuickAction(icon: Icons.workspace_premium_outlined, label: 'Subscription', builder: _subscription),
    ]),
  };

  static Widget _tenants() => const TenantsScreen();
  static Widget _rooms() => const RoomsScreen();
  static Widget _floors() => const FloorsScreen();
  static Widget _kyc() => const KycScreen();
  static Widget _beds() => const BedsScreen();
  static Widget _acMeters() => const AcMetersScreen();
  static Widget _foodMenu() => const FoodMenuScreen();
  static Widget _reviews() => const ReviewsScreen();
  static Widget _payments() => const PaymentsScreen();
  static Widget _invoices() => const InvoicesScreen();
  static Widget _paymentVerifications() => const PaymentVerificationsScreen();
  static Widget _deposits() => const DepositsScreen();
  static Widget _gatePass() => const GatePassesScreen();
  static Widget _complaints() => const ComplaintsScreen();
  static Widget _moveOut() => const MoveOutsScreen();
  static Widget _visitors() => const VisitorRequestsScreen();
  static Widget _roomTransfer() => const RoomTransferRequestsScreen();
  static Widget _bookings() => const BookingRequestsScreen();
  static Widget _leaveRequests() => const LeaveRequestsScreen();
  static Widget _bookVisits() => const BookVisitsScreen();
  static Widget _hostelRules() => const HostelRulesScreen();
  static Widget _reports() => const ReportsScreen();
  static Widget _notices() => const NoticesScreen();
  static Widget _supportTickets() => const SupportTicketsScreen();
  static Widget _staff() => const StaffScreen();
  static Widget _attendance() => const AttendanceScreen();
  static Widget _leaveBalances() => const LeaveBalancesScreen();
  static Widget _calendar() => const CalendarScreen();
  static Widget _gallery() => const GalleryScreen();
  static Widget _subscription() => const SubscriptionScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider).session;
    final propertiesAsync = ref.watch(myPropertiesProvider);
    final unreadAsync = ref.watch(unreadNotificationCountProvider);
    final reportAsync = ref.watch(propertyReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: unreadAsync.maybeWhen(data: (c) => c > 0, orElse: () => false),
              label: unreadAsync.maybeWhen(data: (c) => Text('$c'), orElse: () => null),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const NotificationsScreen()))
                .then((_) => ref.invalidate(unreadNotificationCountProvider)),
          ),
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () {
          ref.invalidate(propertyReportProvider);
          return ref.refresh(myPropertiesProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text('Welcome back,', style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            Text(session?.name ?? '', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            propertiesAsync.when(
              data: (properties) {
                if (properties.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Center(child: Text('No properties found for your account yet.')),
                  );
                }
                return Column(
                  children: properties.map((p) => _PropertyCard(property: p)).toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Center(child: Text(friendlyErrorMessage(error, 'Could not load properties.'))),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            reportAsync.maybeWhen(
              data: (report) {
                if (report == null) return const SizedBox.shrink();
                final occupancy = report.occupancy;
                final revenue = report.revenue;
                final complaints = report.complaints;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('This Month', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                      childAspectRatio: 1.7,
                      children: [
                        FadeInItem(
                          index: 0,
                          child: StatTile(
                            icon: Icons.meeting_room_outlined,
                            label: 'Occupancy Rate',
                            value: '${occupancy['occupancy_rate'] ?? 0}%',
                          ),
                        ),
                        FadeInItem(
                          index: 1,
                          child: StatTile(
                            icon: Icons.payments_outlined,
                            label: 'Rent Collected',
                            value: '₹${revenue['rent_collected'] ?? 0}',
                            valueColor: AppColors.success,
                          ),
                        ),
                        FadeInItem(
                          index: 2,
                          child: StatTile(
                            icon: Icons.schedule_outlined,
                            label: 'Pending Rent',
                            value: '₹${revenue['pending_rent'] ?? 0}',
                            valueColor: AppColors.warning,
                          ),
                        ),
                        FadeInItem(
                          index: 3,
                          child: StatTile(
                            icon: Icons.report_problem_outlined,
                            label: 'Open Complaints',
                            value: '${complaints['pending'] ?? 0}',
                            valueColor: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),
            for (final entry in _groups.entries) ...[
              Text(entry.key, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1,
                children: [
                  for (final (i, action) in entry.value.actions.indexed)
                    FadeInItem(
                      index: i,
                      child: QuickActionCard(
                        icon: action.icon,
                        label: action.label,
                        accent: entry.value.accent,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => action.builder())),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ],
        ),
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    final occupancyFraction = property.totalRooms > 0 ? 1 - (property.availableRooms / property.totalRooms) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), AppColors.primary, Color(0xFF3B82F6)],
        ),
        boxShadow: AppShadows.raised,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(AppRadius.md)),
            child: const Icon(Icons.apartment_outlined, color: Colors.white),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(property.name, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 2),
                Text('${property.city}, ${property.state}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: occupancyFraction.clamp(0.0, 1.0)),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${property.availableRooms}/${property.totalRooms}', style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
              const Text('available', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
