import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/bed.dart';
import '../../data/models/booking.dart';
import '../../data/models/hostel_rule.dart';
import '../../data/models/payment.dart';
import '../../data/models/room_transfer_request.dart';
import '../repositories/ac_meter_repository.dart';
import '../repositories/attendance_repository.dart';
import '../repositories/bed_repository.dart';
import '../repositories/calendar_repository.dart';
import '../repositories/booking_repository.dart';
import '../repositories/complaint_repository.dart';
import '../repositories/deposit_repository.dart';
import '../repositories/floor_amenity_repository.dart';
import '../repositories/floor_repository.dart';
import '../repositories/food_menu_repository.dart';
import '../repositories/gallery_repository.dart';
import '../repositories/gate_pass_repository.dart';
import '../repositories/hostel_rule_repository.dart';
import '../repositories/invoice_repository.dart';
import '../repositories/leave_balance_repository.dart';
import '../repositories/kyc_repository.dart';
import '../repositories/leave_repository.dart';
import '../repositories/move_out_repository.dart';
import '../repositories/notice_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/payment_repository.dart';
import '../repositories/payment_verification_repository.dart';
import '../repositories/profile_repository.dart';
import '../repositories/report_repository.dart';
import '../repositories/owner_gate_pass_scan_repository.dart';
import '../repositories/review_repository.dart';
import '../repositories/room_repository.dart';
import '../repositories/room_transfer_repository.dart';
import '../repositories/search_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/staff_repository.dart';
import '../repositories/subscription_repository.dart';
import '../repositories/support_ticket_repository.dart';
import '../repositories/tenant_repository.dart';
import '../repositories/visit_booking_repository.dart';
import '../repositories/visitor_request_repository.dart';
import 'auth_providers.dart';
import 'property_providers.dart';

/// The property every property-scoped repository call is currently scoped
/// to — the owner's explicitly chosen "active" property (set via the
/// Hostels screen's "Switch to this hostel" action) when one is set and
/// still among the owner's properties, otherwise the first property
/// returned by the API. Resolved once here so every call site shares the
/// same lookup instead of re-deriving it.
final myFirstPropertyIdProvider = FutureProvider.autoDispose((ref) async {
  final properties = await ref.watch(myPropertiesProvider.future);
  if (properties.isEmpty) return null;

  final active = ref.watch(activePropertyControllerProvider);
  if (active != null && properties.any((p) => p.id == active)) {
    return active;
  }
  return properties.first.id;
});

final tenantRepositoryProvider = Provider<TenantRepository>((ref) => TenantRepository(ref.watch(apiClientProvider)));

final roomRepositoryProvider = Provider<RoomRepository>((ref) => RoomRepository(ref.watch(apiClientProvider)));

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) => PaymentRepository(ref.watch(apiClientProvider)));

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) => InvoiceRepository(ref.watch(apiClientProvider)));

final gatePassRepositoryProvider = Provider<GatePassRepository>((ref) => GatePassRepository(ref.watch(apiClientProvider)));

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => NotificationRepository(ref.watch(apiClientProvider)));

final complaintRepositoryProvider = Provider<ComplaintRepository>((ref) => ComplaintRepository(ref.watch(apiClientProvider)));

final kycRepositoryProvider = Provider<KycRepository>((ref) => KycRepository(ref.watch(apiClientProvider)));

final moveOutRepositoryProvider = Provider<MoveOutRepository>((ref) => MoveOutRepository(ref.watch(apiClientProvider)));

final visitorRequestRepositoryProvider =
    Provider<VisitorRequestRepository>((ref) => VisitorRequestRepository(ref.watch(apiClientProvider)));

final profileRepositoryProvider = Provider<ProfileRepository>((ref) => ProfileRepository(ref.watch(apiClientProvider)));

final ownerProfileProvider = FutureProvider.autoDispose((ref) => ref.watch(profileRepositoryProvider).get());

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => SettingsRepository(ref.watch(apiClientProvider)));

final hostelSettingsProvider = FutureProvider.autoDispose((ref) => ref.watch(settingsRepositoryProvider).get());

final floorRepositoryProvider = Provider<FloorRepository>((ref) => FloorRepository(ref.watch(apiClientProvider)));

final floorsProvider = FutureProvider.autoDispose((ref) => ref.watch(floorRepositoryProvider).list());

final floorAmenityRepositoryProvider =
    Provider<FloorAmenityRepository>((ref) => FloorAmenityRepository(ref.watch(apiClientProvider)));

final floorAmenitiesProvider = FutureProvider.autoDispose((ref) => ref.watch(floorAmenityRepositoryProvider).list());

final searchRepositoryProvider = Provider<SearchRepository>((ref) => SearchRepository(ref.watch(apiClientProvider)));

final ownerGatePassScanRepositoryProvider =
    Provider<OwnerGatePassScanRepository>((ref) => OwnerGatePassScanRepository(ref.watch(apiClientProvider)));

final tenantsProvider = FutureProvider.autoDispose((ref) => ref.watch(tenantRepositoryProvider).list());

final roomsProvider = FutureProvider.autoDispose((ref) => ref.watch(roomRepositoryProvider).list());

/// Payments are scoped to a property — see [myFirstPropertyIdProvider].
final paymentsProvider = FutureProvider.autoDispose<List<Payment>>((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return const <Payment>[];
  return ref.watch(paymentRepositoryProvider).listByProperty(propertyId);
});

final invoicesProvider = FutureProvider.autoDispose((ref) => ref.watch(invoiceRepositoryProvider).list());

final gatePassesProvider = FutureProvider.autoDispose((ref) => ref.watch(gatePassRepositoryProvider).list());

final notificationsProvider = FutureProvider.autoDispose((ref) => ref.watch(notificationRepositoryProvider).list());

final unreadNotificationCountProvider = FutureProvider.autoDispose((ref) => ref.watch(notificationRepositoryProvider).unreadCount());

final complaintsProvider = FutureProvider.autoDispose((ref) => ref.watch(complaintRepositoryProvider).list());

final kycDocumentsProvider = FutureProvider.autoDispose((ref) => ref.watch(kycRepositoryProvider).list());

final moveOutRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(moveOutRepositoryProvider).listPending());

final visitorRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(visitorRequestRepositoryProvider).list());

final hostelRuleRepositoryProvider = Provider<HostelRuleRepository>((ref) => HostelRuleRepository(ref.watch(apiClientProvider)));

final roomTransferRepositoryProvider =
    Provider<RoomTransferRepository>((ref) => RoomTransferRepository(ref.watch(apiClientProvider)));

final bookingRepositoryProvider = Provider<BookingRepository>((ref) => BookingRepository(ref.watch(apiClientProvider)));

final bedRepositoryProvider = Provider<BedRepository>((ref) => BedRepository(ref.watch(apiClientProvider)));

final reportRepositoryProvider = Provider<ReportRepository>((ref) => ReportRepository(ref.watch(apiClientProvider)));

final hostelRulesProvider = FutureProvider.autoDispose<List<HostelRule>>((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return const <HostelRule>[];
  return ref.watch(hostelRuleRepositoryProvider).listByProperty(propertyId);
});

final roomTransferRequestsProvider = FutureProvider.autoDispose<List<RoomTransferRequest>>((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return const <RoomTransferRequest>[];
  return ref.watch(roomTransferRepositoryProvider).listByProperty(propertyId);
});

final availableBedsProvider = FutureProvider.autoDispose<List<Bed>>((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return const <Bed>[];
  return ref.watch(bedRepositoryProvider).listAvailableByProperty(propertyId);
});

final bedsProvider = FutureProvider.autoDispose<List<Bed>>((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return const <Bed>[];
  return ref.watch(bedRepositoryProvider).listByProperty(propertyId);
});

final pendingBookingsProvider = FutureProvider.autoDispose<List<Booking>>((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return const <Booking>[];
  final all = await ref.watch(bookingRepositoryProvider).listByProperty(propertyId);
  return all.where((b) => b.status == 'pending').toList();
});

final propertyReportProvider = FutureProvider.autoDispose((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return null;
  return ref.watch(reportRepositoryProvider).summary(propertyId);
});

/// Same summary endpoint as [propertyReportProvider] but over a trailing
/// 6-month window — [propertyReportProvider] defaults to "this month" (a
/// single bucket), which isn't enough data points for the Dashboard's
/// revenue/occupancy trend chart.
final propertyChartsReportProvider = FutureProvider.autoDispose((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return null;
  final now = DateTime.now();
  final from = DateTime(now.year, now.month - 5, 1);
  String fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  return ref.watch(reportRepositoryProvider).summary(propertyId, from: fmt(from), to: fmt(now));
});

final paymentVerificationRepositoryProvider =
    Provider<PaymentVerificationRepository>((ref) => PaymentVerificationRepository(ref.watch(apiClientProvider)));

final depositRepositoryProvider = Provider<DepositRepository>((ref) => DepositRepository(ref.watch(apiClientProvider)));

final paymentVerificationsProvider = FutureProvider.autoDispose((ref) => ref.watch(paymentVerificationRepositoryProvider).list());

final depositsProvider = FutureProvider.autoDispose((ref) => ref.watch(depositRepositoryProvider).list());

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) => NoticeRepository(ref.watch(apiClientProvider)));

final noticesProvider = FutureProvider.autoDispose((ref) => ref.watch(noticeRepositoryProvider).list());

final leaveRepositoryProvider = Provider<LeaveRepository>((ref) => LeaveRepository(ref.watch(apiClientProvider)));

final staffLeaveRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(leaveRepositoryProvider).listStaff());

final tenantLeaveRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(leaveRepositoryProvider).listTenant());

final visitBookingRepositoryProvider = Provider<VisitBookingRepository>((ref) => VisitBookingRepository(ref.watch(apiClientProvider)));

final bookVisitsProvider = FutureProvider.autoDispose((ref) => ref.watch(visitBookingRepositoryProvider).list());

final supportTicketRepositoryProvider =
    Provider<SupportTicketRepository>((ref) => SupportTicketRepository(ref.watch(apiClientProvider)));

final supportTicketsProvider = FutureProvider.autoDispose((ref) => ref.watch(supportTicketRepositoryProvider).list());

final acMeterRepositoryProvider = Provider<AcMeterRepository>((ref) => AcMeterRepository(ref.watch(apiClientProvider)));

final acMetersProvider = FutureProvider.autoDispose((ref) => ref.watch(acMeterRepositoryProvider).list());

final foodMenuRepositoryProvider = Provider<FoodMenuRepository>((ref) => FoodMenuRepository(ref.watch(apiClientProvider)));

final foodMenuProvider = FutureProvider.autoDispose((ref) => ref.watch(foodMenuRepositoryProvider).list());

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) => ReviewRepository(ref.watch(apiClientProvider)));

final reviewsProvider = FutureProvider.autoDispose((ref) => ref.watch(reviewRepositoryProvider).list());

final staffRepositoryProvider = Provider<StaffRepository>((ref) => StaffRepository(ref.watch(apiClientProvider)));

final staffProvider = FutureProvider.autoDispose((ref) => ref.watch(staffRepositoryProvider).list());

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) => SubscriptionRepository(ref.watch(apiClientProvider)));

final subscriptionStatusProvider = FutureProvider.autoDispose((ref) => ref.watch(subscriptionRepositoryProvider).status());

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) => AttendanceRepository(ref.watch(apiClientProvider)));

final attendanceSummaryProvider = FutureProvider.autoDispose((ref) {
  final now = DateTime.now();
  final month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
  return ref.watch(attendanceRepositoryProvider).monthlySummary(month);
});

final leaveBalanceRepositoryProvider = Provider<LeaveBalanceRepository>((ref) => LeaveBalanceRepository(ref.watch(apiClientProvider)));

final leaveBalancesProvider = FutureProvider.autoDispose((ref) => ref.watch(leaveBalanceRepositoryProvider).list());

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) => CalendarRepository(ref.watch(apiClientProvider)));

final calendarEventsProvider = FutureProvider.autoDispose.family((ref, String view) => ref.watch(calendarRepositoryProvider).events(view: view));

final galleryRepositoryProvider = Provider<GalleryRepository>((ref) => GalleryRepository(ref.watch(apiClientProvider)));

final galleryImagesProvider = FutureProvider.autoDispose((ref) => ref.watch(galleryRepositoryProvider).list());
