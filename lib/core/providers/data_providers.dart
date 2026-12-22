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
import '../../data/models/property.dart';
import 'auth_providers.dart';
import 'prefs_provider.dart';

export 'context_providers.dart';

/// The hostel the app is showing: the owner's saved choice (dashboard
/// hostel sheet), or — when nothing is saved or that hostel is gone — the
/// oldest one (the API lists newest first). Every property-scoped provider
/// watches this, so switching hostels refreshes them all.
final selectedPropertyProvider = FutureProvider.autoDispose<Property?>((ref) async {
  await ref.read(selectedPropertyIdPrefProvider.notifier).loaded;
  final savedId = ref.watch(selectedPropertyIdPrefProvider);
  final properties = await ref.watch(myPropertiesProvider.future);
  if (properties.isEmpty) return null;
  final saved = properties.where((p) => p.id == savedId).firstOrNull;
  if (saved != null) return saved;
  final dated = properties.where((p) => p.createdAt != null).toList()..sort((a, b) => a.createdAt!.compareTo(b.createdAt!));
  return dated.isNotEmpty ? dated.first : properties.first;
});

/// Id of [selectedPropertyProvider] (kept under its old name: every
/// property-scoped repository call goes through it).
final myFirstPropertyIdProvider = FutureProvider.autoDispose((ref) async {
  final property = await ref.watch(selectedPropertyProvider.future);
  return property?.id;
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

/// Payments of the selected hostel.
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

final paymentVerificationRepositoryProvider =
    Provider<PaymentVerificationRepository>((ref) => PaymentVerificationRepository(ref.watch(apiClientProvider)));

final depositRepositoryProvider = Provider<DepositRepository>((ref) => DepositRepository(ref.watch(apiClientProvider)));

final paymentVerificationsProvider = FutureProvider.autoDispose((ref) => ref.watch(paymentVerificationRepositoryProvider).list());

final depositsProvider = FutureProvider.autoDispose((ref) => ref.watch(depositRepositoryProvider).list());

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) => NoticeRepository(ref.watch(apiClientProvider)));

final broadcastRepositoryProvider = Provider<BroadcastRepository>((ref) => BroadcastRepository(ref.watch(apiClientProvider)));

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
