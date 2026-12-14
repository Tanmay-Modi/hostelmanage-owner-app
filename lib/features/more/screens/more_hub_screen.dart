import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/icon_tile.dart';
import '../../ac_meters/screens/ac_meters_screen.dart';
import '../../attendance/screens/attendance_screen.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../deposits/screens/deposits_screen.dart';
import '../../floors/screens/floors_screen.dart';
import '../../gallery/screens/gallery_screen.dart';
import '../../hostel_rules/screens/hostel_rules_screen.dart';
import '../../invoices/screens/invoices_screen.dart';
import '../../kyc/screens/kyc_screen.dart';
import '../../leave/screens/leave_requests_screen.dart';
import '../../leave_balances/screens/leave_balances_screen.dart';
import '../../move_out/screens/move_outs_screen.dart';
import '../../notices/screens/notices_screen.dart';
import '../../payment_verification/screens/payment_verifications_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../properties/screens/hostels_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../reviews/screens/reviews_screen.dart';
import '../../room_transfer/screens/room_transfer_requests_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../subscription/screens/subscription_screen.dart';
import '../../support_tickets/screens/support_tickets_screen.dart';
import '../../visitor_requests/screens/visitor_requests_screen.dart';
import '../../book_visit/screens/book_visits_screen.dart';

class _MoreEntry {
  const _MoreEntry({required this.icon, required this.tileColor, required this.title, required this.builder});

  final IconData icon;
  final TileColor tileColor;
  final String title;
  final Widget Function() builder;
}

/// Categorized catch-all hub for every module that doesn't get its own
/// bottom tab — the design prototype's "More" tab. Mostly a relocation of
/// navigation entries that used to live in the Dashboard's quick-action grid.
class MoreHubScreen extends ConsumerWidget {
  const MoreHubScreen({super.key});

  static const _property = <_MoreEntry>[
    _MoreEntry(icon: LucideIcons.building, tileColor: TileColor.indigo, title: 'Hostels', builder: _hostels),
    _MoreEntry(icon: LucideIcons.layers, tileColor: TileColor.blue, title: 'Floors', builder: _floors),
    _MoreEntry(icon: LucideIcons.calendar_days, tileColor: TileColor.violet, title: 'Calendar', builder: _calendar),
    _MoreEntry(icon: LucideIcons.image, tileColor: TileColor.teal, title: 'Gallery', builder: _gallery),
    _MoreEntry(icon: LucideIcons.scroll_text, tileColor: TileColor.slate, title: 'Hostel Rules', builder: _hostelRules),
    _MoreEntry(icon: LucideIcons.wind, tileColor: TileColor.blue, title: 'AC Meters', builder: _acMeters),
    _MoreEntry(icon: LucideIcons.crown, tileColor: TileColor.amber, title: 'Subscription', builder: _subscription),
  ];

  static const _tenant = <_MoreEntry>[
    _MoreEntry(icon: LucideIcons.file_check, tileColor: TileColor.green, title: 'KYC Documents', builder: _kyc),
    _MoreEntry(icon: LucideIcons.door_open, tileColor: TileColor.red, title: 'Move-Out', builder: _moveOut),
    _MoreEntry(icon: LucideIcons.user_check, tileColor: TileColor.blue, title: 'Visitor Requests', builder: _visitors),
    _MoreEntry(icon: LucideIcons.arrow_left_right, tileColor: TileColor.violet, title: 'Room Transfer', builder: _roomTransfer),
    _MoreEntry(icon: LucideIcons.calendar_check, tileColor: TileColor.teal, title: 'Visit Bookings', builder: _bookVisits),
    _MoreEntry(icon: LucideIcons.calendar_x, tileColor: TileColor.amber, title: 'Leave Requests', builder: _leaveRequests),
    _MoreEntry(icon: LucideIcons.star, tileColor: TileColor.indigo, title: 'Reviews', builder: _reviews),
  ];

  static const _finance = <_MoreEntry>[
    _MoreEntry(icon: LucideIcons.receipt, tileColor: TileColor.blue, title: 'Invoices', builder: _invoices),
    _MoreEntry(icon: LucideIcons.shield_check, tileColor: TileColor.green, title: 'Verify Payments', builder: _paymentVerifications),
    _MoreEntry(icon: LucideIcons.piggy_bank, tileColor: TileColor.amber, title: 'Deposits', builder: _deposits),
    _MoreEntry(icon: LucideIcons.megaphone, tileColor: TileColor.violet, title: 'Notices', builder: _notices),
    _MoreEntry(icon: LucideIcons.chart_column, tileColor: TileColor.teal, title: 'Reports', builder: _reports),
  ];

  static const _admin = <_MoreEntry>[
    _MoreEntry(icon: LucideIcons.clipboard_check, tileColor: TileColor.blue, title: 'Attendance', builder: _attendance),
    _MoreEntry(icon: LucideIcons.calendar_x, tileColor: TileColor.red, title: 'Leave Balances', builder: _leaveBalances),
    _MoreEntry(icon: LucideIcons.life_buoy, tileColor: TileColor.indigo, title: 'Support Tickets', builder: _supportTickets),
    _MoreEntry(icon: LucideIcons.settings, tileColor: TileColor.slate, title: 'Settings', builder: _settings),
  ];

  static Widget _hostels() => const HostelsScreen();
  static Widget _floors() => const FloorsScreen();
  static Widget _calendar() => const CalendarScreen();
  static Widget _gallery() => const GalleryScreen();
  static Widget _hostelRules() => const HostelRulesScreen();
  static Widget _acMeters() => const AcMetersScreen();
  static Widget _subscription() => const SubscriptionScreen();
  static Widget _kyc() => const KycScreen();
  static Widget _moveOut() => const MoveOutsScreen();
  static Widget _visitors() => const VisitorRequestsScreen();
  static Widget _roomTransfer() => const RoomTransferRequestsScreen();
  static Widget _bookVisits() => const BookVisitsScreen();
  static Widget _leaveRequests() => const LeaveRequestsScreen();
  static Widget _reviews() => const ReviewsScreen();
  static Widget _invoices() => const InvoicesScreen();
  static Widget _paymentVerifications() => const PaymentVerificationsScreen();
  static Widget _deposits() => const DepositsScreen();
  static Widget _notices() => const NoticesScreen();
  static Widget _reports() => const ReportsScreen();
  static Widget _attendance() => const AttendanceScreen();
  static Widget _leaveBalances() => const LeaveBalancesScreen();
  static Widget _supportTickets() => const SupportTicketsScreen();
  static Widget _settings() => const SettingsScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider).session;

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        children: [
          AppListCard(
            leading: const IconTile(icon: LucideIcons.user, tileColor: TileColor.indigo),
            title: session?.name ?? 'Your Profile',
            subtitle: 'View and edit your profile',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          const SizedBox(height: AppSpacing.md),
          ..._section(context, 'Property', _property),
          ..._section(context, 'Tenant', _tenant),
          ..._section(context, 'Finance', _finance),
          ..._section(context, 'Administration', _admin),
        ],
      ),
    );
  }

  List<Widget> _section(BuildContext context, String title, List<_MoreEntry> entries) {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 4),
        child: Text(title, style: Theme.of(context).textTheme.labelSmall),
      ),
      for (final entry in entries)
        AppListCard(
          leading: IconTile(icon: entry.icon, tileColor: entry.tileColor),
          title: entry.title,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => entry.builder())),
        ),
      const SizedBox(height: AppSpacing.sm),
    ];
  }
}
