import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../ac_meters/screens/ac_meters_screen.dart';
import '../../attendance/screens/attendance_screen.dart';
import '../../beds/screens/beds_screen.dart';
import '../../book_visit/screens/book_visits_screen.dart';
import '../../bookings/screens/booking_requests_screen.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../complaints/screens/complaints_screen.dart';
import '../../deposits/screens/deposits_screen.dart';
import '../../food_menu/screens/food_menu_screen.dart';
import '../../gallery/screens/gallery_screen.dart';
import '../../gate_pass/screens/gate_passes_screen.dart';
import '../../hostel_rules/screens/hostel_rules_screen.dart';
import '../../hostels/screens/hostels_screen.dart';
import '../../invoices/screens/invoices_screen.dart';
import '../../kyc/screens/kyc_screen.dart';
import '../../leave/screens/leave_requests_screen.dart';
import '../../leave_balances/screens/leave_balances_screen.dart';
import '../../move_out/screens/move_outs_screen.dart';
import '../../broadcast/screens/broadcast_screen.dart';
import '../../notices/screens/notices_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../operations/screens/operations_screen.dart';
import '../../payment_verification/screens/payment_verifications_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../reviews/screens/reviews_screen.dart';
import '../../room_transfer/screens/room_transfer_requests_screen.dart';
import '../../rooms/screens/rooms_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../shell/screens/owner_shell.dart';
import '../../staff/screens/staff_screen.dart';
import '../../subscription/screens/subscription_screen.dart';
import '../../support_tickets/screens/support_tickets_screen.dart';
import '../../tenants/screens/add_edit_tenant_screen.dart';
import '../../tenants/screens/tenants_screen.dart' show TenantsScreen;
import '../../visitor_requests/screens/visitor_requests_screen.dart';

/// Shared sign-out flow (`A.logout`): confirm, then clear the session.
Future<void> confirmSignOut(BuildContext context, WidgetRef ref) async {
  final ok = await confirmDialog(
    context,
    title: 'Sign out?',
    message: 'You’ll need an OTP to sign in again on this device.',
    ok: 'Sign out',
    icon: 'logout',
  );
  if (ok) await ref.read(sessionControllerProvider.notifier).logout();
}

/// Prototype `SCREENS.more`.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final session = ref.watch(sessionControllerProvider).session;
    final props = ref.watch(myPropertiesProvider).valueOrNull;
    final tenants = ref.watch(tenantsProvider).valueOrNull;
    final rooms = ref.watch(roomsProvider).valueOrNull;
    final beds = ref.watch(bedsProvider).valueOrNull;
    final kyc = ref.watch(kycDocumentsProvider).valueOrNull;
    final gp = ref.watch(gatePassesProvider).valueOrNull;
    final cs = ref.watch(complaintsProvider).valueOrNull;
    final staff = ref.watch(staffProvider).valueOrNull;
    final unread = ref.watch(unreadNotificationCountProvider).valueOrNull;
    final moveOuts = ref.watch(moveOutRequestsProvider).valueOrNull;

    final opsN = (gp ?? const []).where((g) => g.status == 'pending').length + (cs ?? const []).where((x) => x.status == 'open').length;
    final name = session?.name ?? '';
    final propName = ref.watch(selectedPropertyProvider).valueOrNull?.name;

    Widget item(String icon, Tone tone, String label, VoidCallback onTap, {String? sub}) => HmListItem(
          compact: true,
          leading: HmTile(icon: icon, tone: tone, size: 36, iconSize: 17),
          title: label,
          subtitle: sub,
          chevron: true,
          onTap: onTap,
        );
    void go(Widget w, {bool form = false}) => hmPush(context, w, form: form);
    List<Widget> group(String t, List<Widget> items) => [GroupLabel(t), HmList(children: items)];

    return HmScreen(
      title: 'More',
      children: [
        HmCard(
          onTap: () => go(const ProfileScreen()),
          child: Row(children: [
            HmAvatar(name: name.isEmpty ? '?' : name, index: 0, size: 54, fontSize: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name.isEmpty ? 'Owner' : name, style: hmText(17, w: 700, color: c.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  [
                    'Owner',
                    if (props != null) plural(props.length, 'hostel'),
                    if (propName != null) propName,
                  ].join(' · '),
                  style: T.small(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ]),
            ),
            HmIcon('right', size: 18, color: c.text),
          ]),
        ),
        const SizedBox(height: 14),
        // The bottom bar no longer has an Operations tab; this keeps the
        // existing Operations screen (gate passes, complaints) one tap away.
        HmList(children: [
          item('ops', Tone.violet, 'Today\'s operations', () => go(const OperationsScreen()), sub: opsN == 0 ? 'Gate passes & complaints' : '$opsN waiting for you'),
        ]),
        ...group('Property management', [
          item('building', Tone.indigo, 'Hostels', () => go(const HostelsScreen()), sub: props == null ? null : plural(props.length, 'property').replaceAll('propertys', 'properties')),
          item('door', Tone.blue, 'Rooms', () => go(const RoomsScreen()), sub: rooms == null ? null : plural(rooms.length, 'room')),
          item('bed', Tone.blue, 'Beds & availability', () => go(const BedsScreen(), form: true),
              sub: beds == null ? null : '${beds.where((b) => (b.status ?? '') == 'available').length} beds available'),
        ]),
        ...group('Tenant management', [
          item('users', Tone.indigo, 'Tenants', () => go(const TenantsScreen()), sub: tenants == null ? null : '${tenants.length} total'),
          item('idcard', Tone.amber, 'KYC documents', () => go(const KycScreen()),
              sub: kyc == null ? null : '${kyc.where((k) => k.overallStatus == 'pending' || k.overallStatus == 'submitted').length} pending'),
          item('userPlus', Tone.green, 'Check-in', () => go(const AddEditTenantScreen(), form: true), sub: 'Add a new tenant'),
          item('logout', Tone.slate, 'Check-out', () => go(const MoveOutsScreen(), form: true), sub: moveOuts == null ? null : '${moveOuts.length} upcoming'),
          item('ticket', Tone.blue, 'Booking requests', () => go(const BookingRequestsScreen(), form: true)),
          item('swap', Tone.violet, 'Room transfers', () => go(const RoomTransferRequestsScreen(), form: true)),
          item('userCheck', Tone.teal, 'Visitor requests', () => go(const VisitorRequestsScreen(), form: true)),
          item('calendar', Tone.indigo, 'Visit bookings', () => go(const BookVisitsScreen(), form: true)),
          item('megaphone', Tone.amber, 'Notices', () => go(const NoticesScreen(), form: true)),
          item('chat', Tone.green, 'WhatsApp broadcast', () => go(const BroadcastScreen(), form: true), sub: 'Send messages to all tenants'),
        ]),
        ...group('Finance', [
          item('wallet', Tone.green, 'Rent & payments', () => HmShell.go(HmShell.payments)),
          item('chart', Tone.teal, 'Reports', () => go(const ReportsScreen())),
          item('vault', Tone.slate, 'Deposits', () => go(const DepositsScreen(), form: true)),
          item('receipt', Tone.indigo, 'Invoices', () => go(const InvoicesScreen(), form: true)),
          item('checkCircle', Tone.green, 'Payment verification', () => go(const PaymentVerificationsScreen(), form: true)),
        ]),
        ...group('Operations', [
          item('qr', Tone.violet, 'Gate pass', () => go(const GatePassesScreen()), sub: gp == null ? null : '${gp.where((g) => g.status == 'pending').length} waiting'),
          item('wrench', Tone.blue, 'Complaints', () => go(const ComplaintsScreen()),
              sub: cs == null ? null : '${cs.where((x) => x.status == 'open' || x.status == 'in_progress').length} open'),
          item('food', Tone.amber, 'Food & mess', () => go(const FoodMenuScreen())),
          item('briefcase', Tone.teal, 'Staff', () => go(const StaffScreen()), sub: staff == null ? null : plural(staff.length, 'member')),
          item('clock', Tone.indigo, 'Attendance', () => go(const AttendanceScreen(), form: true)),
          item('calendar', Tone.blue, 'Leave requests', () => go(const LeaveRequestsScreen(), form: true)),
          item('history', Tone.slate, 'Leave balances', () => go(const LeaveBalancesScreen(), form: true)),
          item('snow', Tone.blue, 'AC meters', () => go(const AcMetersScreen(), form: true)),
          item('file', Tone.slate, 'Hostel rules', () => go(const HostelRulesScreen(), form: true)),
        ]),
        ...group('Administration', [
          item('bell', Tone.red, 'Notifications', () => go(const NotificationsScreen()), sub: unread == null ? null : '$unread unread'),
          item('gear', Tone.slate, 'Settings', () => go(const SettingsScreen())),
          item('user', Tone.indigo, 'Profile', () => go(const ProfileScreen())),
          item('help', Tone.blue, 'Help & support', () => go(const SupportTicketsScreen(), form: true)),
          item('sparkle', Tone.amber, 'Reviews', () => go(const ReviewsScreen(), form: true)),
          item('image', Tone.violet, 'Gallery', () => go(const GalleryScreen(), form: true)),
          item('calendar', Tone.teal, 'Calendar', () => go(const CalendarScreen(), form: true)),
          // Hidden in the native iOS app only. Not dart:io's Platform.isIOS:
          // that throws on web and left the whole More screen blank.
          if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) item('card', Tone.indigo, 'Subscription', () => go(const SubscriptionScreen(), form: true)),
        ]),
        const SizedBox(height: 20),
        HmButton(label: 'Sign out', icon: 'logout', kind: BtnKind.danger, block: true, onTap: () => confirmSignOut(context, ref)),
      ],
    );
  }
}
