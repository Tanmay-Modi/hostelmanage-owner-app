import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/payment.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/avatar_circle.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/filter_chips.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/swipeable_row.dart';
import '../../../shared/utils/error_message.dart';
import '../../payments/screens/record_payment_screen.dart';
import 'add_edit_tenant_screen.dart';
import 'tenant_detail_screen.dart';

enum _RentStatus { paid, due, overdue, unknown }

/// A tenant's current rent status, derived from their most recent payment
/// record (by due date) — there's no dedicated "current status" field on
/// the tenant itself, so this mirrors what the payments list already knows.
_RentStatus _rentStatusOf(Tenant tenant, List<Payment> payments) {
  final mine = payments.where((p) => p.tenantId == tenant.id).toList()..sort((a, b) => b.dueDate.compareTo(a.dueDate));
  if (mine.isEmpty) return _RentStatus.unknown;
  switch (mine.first.status) {
    case 'paid':
    case 'waived':
    case 'refunded':
      return _RentStatus.paid;
    case 'overdue':
      return _RentStatus.overdue;
    default:
      return _RentStatus.due;
  }
}

Payment? _latestPaymentOf(Tenant tenant, List<Payment> payments) {
  final mine = payments.where((p) => p.tenantId == tenant.id).toList()..sort((a, b) => b.dueDate.compareTo(a.dueDate));
  return mine.isEmpty ? null : mine.first;
}

class TenantsScreen extends ConsumerStatefulWidget {
  const TenantsScreen({super.key});

  @override
  ConsumerState<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends ConsumerState<TenantsScreen> {
  String _filter = 'all';

  Future<void> _call(String? phone) async {
    if (phone == null) return;
    await launchUrl(Uri.parse('tel:$phone'));
  }

  Future<void> _whatsapp(String? phone) async {
    if (phone == null) return;
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    await launchUrl(Uri.parse('https://wa.me/$digits'), mode: LaunchMode.externalApplication);
  }

  List<Tenant> _applyFilter(List<Tenant> tenants, List<Payment> payments, Set<String> onNoticeIds) {
    switch (_filter) {
      case 'paid':
        return tenants.where((t) => _rentStatusOf(t, payments) == _RentStatus.paid).toList();
      case 'due':
        return tenants.where((t) => _rentStatusOf(t, payments) == _RentStatus.due).toList();
      case 'overdue':
        return tenants.where((t) => _rentStatusOf(t, payments) == _RentStatus.overdue).toList();
      case 'kyc_pending':
        return tenants.where((t) => t.kycStatus != 'verified').toList();
      case 'on_notice':
        return tenants.where((t) => onNoticeIds.contains(t.id)).toList();
      default:
        return tenants;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tenantsAsync = ref.watch(tenantsProvider);
    final paymentsAsync = ref.watch(paymentsProvider);
    final moveOutsAsync = ref.watch(moveOutRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tenants')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
        ),
        child: const Icon(LucideIcons.plus),
      ),
      body: tenantsAsync.when(
        data: (tenants) {
          final payments = paymentsAsync.maybeWhen(data: (list) => list, orElse: () => const <Payment>[]);
          final onNoticeIds = moveOutsAsync.maybeWhen(
            data: (list) => list.map((m) => m.tenantId).whereType<String>().toSet(),
            orElse: () => const <String>{},
          );
          final filtered = _applyFilter(tenants, payments, onNoticeIds);

          return RefreshIndicator(
            onRefresh: () => ref.refresh(tenantsProvider.future),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.sm),
                FilterChips(
                  items: [
                    FilterChipItem(label: 'All', value: 'all', count: tenants.length),
                    FilterChipItem(label: 'Paid', value: 'paid', count: tenants.where((t) => _rentStatusOf(t, payments) == _RentStatus.paid).length),
                    FilterChipItem(label: 'Due', value: 'due', count: tenants.where((t) => _rentStatusOf(t, payments) == _RentStatus.due).length),
                    FilterChipItem(label: 'Overdue', value: 'overdue', count: tenants.where((t) => _rentStatusOf(t, payments) == _RentStatus.overdue).length),
                    FilterChipItem(label: 'KYC Pending', value: 'kyc_pending', count: tenants.where((t) => t.kycStatus != 'verified').length),
                    FilterChipItem(label: 'On Notice', value: 'on_notice', count: tenants.where((t) => onNoticeIds.contains(t.id)).length),
                  ],
                  selected: _filter,
                  onSelected: (v) => setState(() => _filter = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: filtered.isEmpty
                      ? const EmptyState(icon: LucideIcons.users, message: 'No tenants match this filter.')
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final colors = context.colors;
                            final tenant = filtered[index];
                            final rentStatus = _rentStatusOf(tenant, payments);
                            final latestPayment = _latestPaymentOf(tenant, payments);
                            final onNotice = onNoticeIds.contains(tenant.id);

                            return SwipeableRow(
                              itemKey: tenant.id,
                              actions: [
                                SwipeableAction(
                                  icon: LucideIcons.phone,
                                  label: 'Call',
                                  color: AppSwipeColors.blue,
                                  onTap: () => _call(tenant.phone),
                                ),
                                SwipeableAction(
                                  icon: LucideIcons.message_circle,
                                  label: 'WhatsApp',
                                  color: AppSwipeColors.green,
                                  onTap: () => _whatsapp(tenant.phone),
                                ),
                                if (tenant.activeBooking != null)
                                  SwipeableAction(
                                    icon: LucideIcons.wallet,
                                    label: 'Payment',
                                    color: AppSwipeColors.amber,
                                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                      builder: (_) => RecordPaymentScreen(
                                        bookingId: tenant.activeBooking!.id,
                                        tenantName: tenant.name,
                                        suggestedAmount: tenant.activeBooking!.monthlyRent,
                                      ),
                                    )),
                                  ),
                              ],
                              child: AppListCard(
                                leading: AvatarCircle(name: tenant.name),
                                title: tenant.name,
                                subtitle: (tenant.activeBooking != null ? 'Room ${tenant.activeBooking!.roomNumber}' : (tenant.phone ?? tenant.email)) +
                                    (onNotice ? ' · On Notice' : ''),
                                trailing: (rentStatus == _RentStatus.due || rentStatus == _RentStatus.overdue) && latestPayment != null
                                    ? Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '₹${latestPayment.amount.toStringAsFixed(0)}',
                                            style: kTabularNums.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: rentStatus == _RentStatus.overdue ? colors.danger : colors.warning,
                                            ),
                                          ),
                                          Text(
                                            'Due ${latestPayment.dueDate}',
                                            style: TextStyle(fontSize: 11, color: colors.textSecondary),
                                          ),
                                        ],
                                      )
                                    : StatusChip(
                                        label: rentStatus == _RentStatus.paid ? 'Paid' : 'No dues yet',
                                        color: rentStatus == _RentStatus.paid ? colors.success : colors.textSecondary,
                                      ),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => TenantDetailScreen(tenantId: tenant.id)),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(icon: LucideIcons.triangle_exclamation_point, message: friendlyErrorMessage(error, 'Could not load tenants.')),
      ),
    );
  }
}
