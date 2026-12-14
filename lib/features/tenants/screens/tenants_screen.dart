import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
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

  List<Tenant> _applyFilter(List<Tenant> tenants) {
    switch (_filter) {
      case 'active':
        return tenants.where((t) => t.isActive).toList();
      case 'inactive':
        return tenants.where((t) => !t.isActive).toList();
      case 'kyc_pending':
        return tenants.where((t) => t.kycStatus != 'verified').toList();
      default:
        return tenants;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tenantsAsync = ref.watch(tenantsProvider);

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
          final filtered = _applyFilter(tenants);

          return RefreshIndicator(
            onRefresh: () => ref.refresh(tenantsProvider.future),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.sm),
                FilterChips(
                  items: [
                    FilterChipItem(label: 'All', value: 'all', count: tenants.length),
                    FilterChipItem(label: 'Active', value: 'active', count: tenants.where((t) => t.isActive).length),
                    FilterChipItem(label: 'Inactive', value: 'inactive', count: tenants.where((t) => !t.isActive).length),
                    FilterChipItem(label: 'KYC Pending', value: 'kyc_pending', count: tenants.where((t) => t.kycStatus != 'verified').length),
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
                            final tenant = filtered[index];
                            return SwipeableRow(
                              itemKey: tenant.id,
                              actions: [
                                SwipeableAction(
                                  icon: LucideIcons.phone,
                                  label: 'Call',
                                  color: AppColors.blue,
                                  onTap: () => _call(tenant.phone),
                                ),
                                SwipeableAction(
                                  icon: LucideIcons.message_circle,
                                  label: 'WhatsApp',
                                  color: AppColors.success,
                                  onTap: () => _whatsapp(tenant.phone),
                                ),
                                if (tenant.activeBooking != null)
                                  SwipeableAction(
                                    icon: LucideIcons.wallet,
                                    label: 'Payment',
                                    color: AppColors.primary,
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
                                subtitle: tenant.activeBooking != null ? 'Room ${tenant.activeBooking!.roomNumber}' : (tenant.phone ?? tenant.email),
                                trailing: StatusChip(
                                  label: tenant.isActive ? 'Active' : 'Inactive',
                                  color: tenant.isActive ? AppColors.success : AppColors.textSecondary,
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
