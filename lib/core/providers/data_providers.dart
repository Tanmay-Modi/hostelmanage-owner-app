import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/attendance_record.dart';
import '../../data/models/bed.dart';
import '../../data/models/booking.dart';
import '../../data/models/complaint.dart';
import '../../data/models/deposit.dart';
import '../../data/models/hostel_rule.dart';
import '../../data/models/invoice.dart';
import '../../data/models/notice.dart';
import '../../data/models/payment.dart';
import '../../data/models/room_transfer_request.dart';
import '../../data/models/support_ticket.dart';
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
import '../repositories/broadcast_repository.dart';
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
import 'paged.dart';

export 'auth_providers.dart' show selectedPropertyProvider, myFirstPropertyIdProvider;
export 'context_providers.dart';

final tenantRepositoryProvider = Provider<TenantRepository>((ref) => TenantRepository(ref.watch(hostelClientProvider)));

final roomRepositoryProvider = Provider<RoomRepository>((ref) => RoomRepository(ref.watch(hostelClientProvider)));

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) => PaymentRepository(ref.watch(hostelClientProvider)));

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) => InvoiceRepository(ref.watch(hostelClientProvider)));

final gatePassRepositoryProvider = Provider<GatePassRepository>((ref) => GatePassRepository(ref.watch(hostelClientProvider)));

final notificationRepositoryProvider =
    Provider<NotificationRepository>((ref) => NotificationRepository(ref.watch(hostelClientProvider)));

final complaintRepositoryProvider = Provider<ComplaintRepository>((ref) => ComplaintRepository(ref.watch(hostelClientProvider)));

final kycRepositoryProvider = Provider<KycRepository>((ref) => KycRepository(ref.watch(hostelClientProvider)));

final moveOutRepositoryProvider = Provider<MoveOutRepository>((ref) => MoveOutRepository(ref.watch(hostelClientProvider)));

final visitorRequestRepositoryProvider =
    Provider<VisitorRequestRepository>((ref) => VisitorRequestRepository(ref.watch(hostelClientProvider)));

final profileRepositoryProvider = Provider<ProfileRepository>((ref) => ProfileRepository(ref.watch(hostelClientProvider)));

final ownerProfileProvider = FutureProvider.autoDispose((ref) => ref.watch(profileRepositoryProvider).get());

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) => SettingsRepository(ref.watch(hostelClientProvider)));

final onlinePaymentSettingsProvider = FutureProvider.autoDispose((ref) => ref.watch(settingsRepositoryProvider).onlinePayments());

final hostelSettingsProvider = FutureProvider.autoDispose((ref) => ref.watch(settingsRepositoryProvider).get());

final floorRepositoryProvider = Provider<FloorRepository>((ref) => FloorRepository(ref.watch(hostelClientProvider)));

final floorsProvider = FutureProvider.autoDispose((ref) => ref.watch(floorRepositoryProvider).list());

final floorAmenityRepositoryProvider =
    Provider<FloorAmenityRepository>((ref) => FloorAmenityRepository(ref.watch(hostelClientProvider)));

final floorAmenitiesProvider = FutureProvider.autoDispose((ref) => ref.watch(floorAmenityRepositoryProvider).list());

final searchRepositoryProvider = Provider<SearchRepository>((ref) => SearchRepository(ref.watch(hostelClientProvider)));

final ownerGatePassScanRepositoryProvider =
    Provider<OwnerGatePassScanRepository>((ref) => OwnerGatePassScanRepository(ref.watch(hostelClientProvider)));

/// Room numbers can repeat across properties.
final tenantsProvider = FutureProvider.autoDispose((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  final repo = ref.watch(tenantRepositoryProvider);
  if (propertyId == null) return repo.list();
  try {
    return await repo.listByProperty(propertyId);
  } catch (_) {
    final all = await repo.list();
    if (all.isNotEmpty && all.every((t) => t.propertyId == null)) rethrow;
    return all.where((t) => t.propertyId == propertyId).toList();
  }
});

/// Every room of the selected hostel: available, full and under maintenance.
/// Not `/pg/rooms`: that only returns rooms with a free bed, which hid full
/// rooms from the Rooms screen and, through [tenantsProvider], hid the
/// tenants living in them.
final roomsProvider = FutureProvider.autoDispose((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return ref.watch(roomRepositoryProvider).list();
  try {
    return await ref.watch(roomRepositoryProvider).listByProperty(propertyId);
  } catch (_) {
    final all = await ref.watch(roomRepositoryProvider).list();
    return all.where((r) => r.propertyId == null || r.propertyId == propertyId).toList();
  }
});

/// How many months of payments the app shows, this one included.
const kPaymentMonths = 6;

/// Payments of the selected hostel: the last [kPaymentMonths] months and every
/// open bill, however old. See [tenantPaymentsProvider] for a full history.
final paymentsProvider = FutureProvider.autoDispose<List<Payment>>((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return const <Payment>[];
  final now = DateTime.now();
  return ref.watch(paymentRepositoryProvider).listByProperty(propertyId, since: DateTime(now.year, now.month - kPaymentMonths + 1));
});

/// Everything one tenant paid or owes in the selected hostel. Reloads with
/// [paymentsProvider], so a new payment shows in both.
final tenantPaymentsProvider = FutureProvider.autoDispose.family<List<Payment>, String>((ref, tenantId) async {
  ref.watch(paymentsProvider);
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return const <Payment>[];
  return ref.watch(paymentRepositoryProvider).listByProperty(propertyId, tenantId: tenantId);
});

final invoicesProvider = pagedProvider<Invoice>((ref) => ref.watch(invoiceRepositoryProvider).page, (e) => e.id);

final gatePassesProvider = FutureProvider.autoDispose((ref) => ref.watch(gatePassRepositoryProvider).list());

final notificationsProvider = FutureProvider.autoDispose((ref) => ref.watch(notificationRepositoryProvider).list());

final unreadNotificationCountProvider = FutureProvider.autoDispose((ref) => ref.watch(notificationRepositoryProvider).unreadCount());

/// Every complaint that is not solved yet.
final complaintsProvider = FutureProvider.autoDispose((ref) => ref.watch(complaintRepositoryProvider).open());

final closedComplaintsProvider = pagedProvider<Complaint>((ref) => ref.watch(complaintRepositoryProvider).closed, (e) => e.id);

final kycDocumentsProvider = FutureProvider.autoDispose((ref) => ref.watch(kycRepositoryProvider).list());

final moveOutRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(moveOutRepositoryProvider).listPending());

final visitorRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(visitorRequestRepositoryProvider).list());

final hostelRuleRepositoryProvider = Provider<HostelRuleRepository>((ref) => HostelRuleRepository(ref.watch(hostelClientProvider)));

final roomTransferRepositoryProvider =
    Provider<RoomTransferRepository>((ref) => RoomTransferRepository(ref.watch(hostelClientProvider)));

final bookingRepositoryProvider = Provider<BookingRepository>((ref) => BookingRepository(ref.watch(hostelClientProvider)));

final bedRepositoryProvider = Provider<BedRepository>((ref) => BedRepository(ref.watch(hostelClientProvider)));

final reportRepositoryProvider = Provider<ReportRepository>((ref) => ReportRepository(ref.watch(hostelClientProvider)));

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
  return all.where((b) => b.isRequest).toList();
});

final propertyReportProvider = FutureProvider.autoDispose((ref) async {
  final propertyId = await ref.watch(myFirstPropertyIdProvider.future);
  if (propertyId == null) return null;
  return ref.watch(reportRepositoryProvider).summary(propertyId);
});

final paymentVerificationRepositoryProvider =
    Provider<PaymentVerificationRepository>((ref) => PaymentVerificationRepository(ref.watch(hostelClientProvider)));

final depositRepositoryProvider = Provider<DepositRepository>((ref) => DepositRepository(ref.watch(hostelClientProvider)));

final paymentVerificationsProvider = FutureProvider.autoDispose((ref) => ref.watch(paymentVerificationRepositoryProvider).list());

/// Money of cancelled bookings the owner still has to give back.
final refundsDueProvider = FutureProvider.autoDispose((ref) => ref.watch(paymentVerificationRepositoryProvider).refundsDue());

final depositsProvider = pagedProvider<Deposit>((ref) => ref.watch(depositRepositoryProvider).page, (e) => e.id);

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) => NoticeRepository(ref.watch(hostelClientProvider)));

final broadcastRepositoryProvider = Provider<BroadcastRepository>((ref) => BroadcastRepository(ref.watch(hostelClientProvider)));

final noticesProvider = pagedProvider<Notice>((ref) => ref.watch(noticeRepositoryProvider).page, (e) => e.id);

final leaveRepositoryProvider = Provider<LeaveRepository>((ref) => LeaveRepository(ref.watch(hostelClientProvider)));

final staffLeaveRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(leaveRepositoryProvider).listStaff());

final tenantLeaveRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(leaveRepositoryProvider).listTenant());

final visitBookingRepositoryProvider = Provider<VisitBookingRepository>((ref) => VisitBookingRepository(ref.watch(hostelClientProvider)));

final bookVisitsProvider = FutureProvider.autoDispose((ref) => ref.watch(visitBookingRepositoryProvider).list());

final supportTicketRepositoryProvider =
    Provider<SupportTicketRepository>((ref) => SupportTicketRepository(ref.watch(hostelClientProvider)));

final supportTicketsProvider = pagedProvider<SupportTicket>((ref) => ref.watch(supportTicketRepositoryProvider).page, (e) => e.id);

final acMeterRepositoryProvider = Provider<AcMeterRepository>((ref) => AcMeterRepository(ref.watch(hostelClientProvider)));

final acMetersProvider = FutureProvider.autoDispose((ref) => ref.watch(acMeterRepositoryProvider).list());

final foodMenuRepositoryProvider = Provider<FoodMenuRepository>((ref) => FoodMenuRepository(ref.watch(hostelClientProvider)));

final foodMenuProvider = FutureProvider.autoDispose((ref) => ref.watch(foodMenuRepositoryProvider).list());

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) => ReviewRepository(ref.watch(hostelClientProvider)));

final reviewsProvider = FutureProvider.autoDispose((ref) => ref.watch(reviewRepositoryProvider).list());

final staffRepositoryProvider = Provider<StaffRepository>((ref) => StaffRepository(ref.watch(hostelClientProvider)));

final staffProvider = FutureProvider.autoDispose((ref) => ref.watch(staffRepositoryProvider).list());

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) => SubscriptionRepository(ref.watch(hostelClientProvider)));

final subscriptionStatusProvider = FutureProvider.autoDispose((ref) => ref.watch(subscriptionRepositoryProvider).status());

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) => AttendanceRepository(ref.watch(hostelClientProvider)));

/// By day, as `2026-07-31`.
final attendanceDayProvider = FutureProvider.autoDispose.family<List<AttendanceRecord>, String>((ref, day) => ref.watch(attendanceRepositoryProvider).day(day));

final attendanceSummaryProvider = FutureProvider.autoDispose((ref) {
  final now = DateTime.now();
  final month = '${now.year}-${now.month.toString().padLeft(2, '0')}';
  return ref.watch(attendanceRepositoryProvider).monthlySummary(month);
});

final leaveBalanceRepositoryProvider = Provider<LeaveBalanceRepository>((ref) => LeaveBalanceRepository(ref.watch(hostelClientProvider)));

final leaveBalancesProvider = FutureProvider.autoDispose((ref) => ref.watch(leaveBalanceRepositoryProvider).list());

final calendarRepositoryProvider = Provider<CalendarRepository>((ref) => CalendarRepository(ref.watch(hostelClientProvider)));

final calendarEventsProvider = FutureProvider.autoDispose.family((ref, String view) => ref.watch(calendarRepositoryProvider).events(view: view));

final galleryRepositoryProvider = Provider<GalleryRepository>((ref) => GalleryRepository(ref.watch(hostelClientProvider)));

final galleryImagesProvider = FutureProvider.autoDispose((ref) => ref.watch(galleryRepositoryProvider).list());
