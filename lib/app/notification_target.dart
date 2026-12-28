import 'package:flutter/material.dart';

import '../features/book_visit/screens/book_visits_screen.dart';
import '../features/bookings/screens/booking_requests_screen.dart';
import '../features/complaints/screens/complaint_detail_screen.dart';
import '../features/gate_pass/screens/gate_pass_detail_screen.dart';
import '../features/kyc/screens/kyc_screen.dart';
import '../features/leave/screens/leave_requests_screen.dart';
import '../features/move_out/screens/move_outs_screen.dart';
import '../features/payment_verification/screens/payment_verifications_screen.dart';
import '../features/payments/screens/payments_screen.dart';
import '../features/room_transfer/screens/room_transfer_requests_screen.dart';
import '../features/subscription/screens/subscription_screen.dart';
import '../features/support_tickets/screens/support_ticket_detail_screen.dart';
import '../features/tenants/screens/check_out_screen.dart';
import '../features/tenants/screens/tenant_detail_screen.dart';
import '../features/visitor_requests/screens/visitor_request_detail_screen.dart';

/// The screen a notification is about, or null when the app has none. [route]
/// is the page it opens on the website, [id] the record on that page. Used by
/// a tapped push and by the Notifications screen, so both lead to the same
/// place.
Widget? notificationScreen(String? route, String? id) {
  const prefix = 'admin.hostel_owner.';
  if (route == null || !route.startsWith(prefix)) return null;
  final page = route.substring(prefix.length);

  if (id != null && id.isNotEmpty) {
    final record = switch (page) {
      'booking.check_out' => CheckOutScreen(bookingId: id),
      'complaint.view' => ComplaintDetailScreen(complaintId: id),
      'gate_pass.view' => GatePassDetailScreen(gatePassId: id),
      'support_ticket.view' => SupportTicketDetailScreen(ticketId: id),
      'tenant.view' => TenantDetailScreen(tenantId: id),
      'visitor_request.view' => VisitorRequestDetailScreen(requestId: id),
      _ => null,
    };
    if (record != null) return record;
  }

  return switch (page.split('.').first) {
    'booking' => page == 'booking.view' ? const BookingRequestsScreen() : null,
    'book_visit' => const BookVisitsScreen(),
    'kyc' => const KycScreen(),
    'leave' => const LeaveRequestsScreen(),
    'move_out' => const MoveOutsScreen(),
    'payment' => const PaymentsScreen(),
    'payment_verification' => const PaymentVerificationsScreen(),
    'room_transfer' => const RoomTransferRequestsScreen(),
    'subscription' => const SubscriptionScreen(),
    _ => null,
  };
}
