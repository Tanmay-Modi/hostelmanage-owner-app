import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/complaint_repository.dart';
import '../repositories/gate_pass_repository.dart';
import '../repositories/invoice_repository.dart';
import '../repositories/kyc_repository.dart';
import '../repositories/move_out_repository.dart';
import '../repositories/notification_repository.dart';
import '../repositories/payment_repository.dart';
import '../repositories/profile_repository.dart';
import '../repositories/room_repository.dart';
import '../repositories/tenant_repository.dart';
import '../repositories/visitor_request_repository.dart';
import 'auth_providers.dart';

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

final tenantsProvider = FutureProvider.autoDispose((ref) => ref.watch(tenantRepositoryProvider).list());

final roomsProvider = FutureProvider.autoDispose((ref) => ref.watch(roomRepositoryProvider).list());

/// Payments are scoped to a property, so this depends on [myPropertiesProvider]
/// resolving first and uses the first property — same single-property
/// assumption the dashboard already makes (owners with multiple properties
/// aren't supported by this app yet).
final paymentsProvider = FutureProvider.autoDispose((ref) async {
  final properties = await ref.watch(myPropertiesProvider.future);
  if (properties.isEmpty) return const [];
  return ref.watch(paymentRepositoryProvider).listByProperty(properties.first.id);
});

final invoicesProvider = FutureProvider.autoDispose((ref) => ref.watch(invoiceRepositoryProvider).list());

final gatePassesProvider = FutureProvider.autoDispose((ref) => ref.watch(gatePassRepositoryProvider).list());

final notificationsProvider = FutureProvider.autoDispose((ref) => ref.watch(notificationRepositoryProvider).list());

final unreadNotificationCountProvider = FutureProvider.autoDispose((ref) => ref.watch(notificationRepositoryProvider).unreadCount());

final complaintsProvider = FutureProvider.autoDispose((ref) => ref.watch(complaintRepositoryProvider).list());

final kycDocumentsProvider = FutureProvider.autoDispose((ref) => ref.watch(kycRepositoryProvider).list());

final moveOutRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(moveOutRepositoryProvider).listPending());

final visitorRequestsProvider = FutureProvider.autoDispose((ref) => ref.watch(visitorRequestRepositoryProvider).list());
