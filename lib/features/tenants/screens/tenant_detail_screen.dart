import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../invoices/screens/create_invoice_screen.dart';
import '../../payments/screens/record_payment_screen.dart';
import 'add_edit_tenant_screen.dart';
import '../../../shared/utils/error_message.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';

final _tenantDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(tenantRepositoryProvider).get(id);
});

class TenantDetailScreen extends ConsumerWidget {
  const TenantDetailScreen({super.key, required this.tenantId});

  final String tenantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenantAsync = ref.watch(_tenantDetailProvider(tenantId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tenant'),
        actions: [
          tenantAsync.maybeWhen(
            data: (tenant) => IconButton(
              icon: const Icon(LucideIcons.pencil),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => AddEditTenantScreen(tenant: tenant)))
                  .then((_) => ref.invalidate(_tenantDetailProvider(tenantId))),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: tenantAsync.when(
        data: (tenant) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(tenant.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(tenant.email, style: const TextStyle(color: AppColors.textSecondary)),
              if (tenant.phone != null) Text(tenant.phone!, style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              if (tenant.activeBooking != null) ...[
                AppListCard(
                  leading: const AppListIcon(icon: LucideIcons.door_closed),
                  title: 'Room ${tenant.activeBooking!.roomNumber}',
                  subtitle: 'Checked in ${tenant.activeBooking!.checkIn}',
                  trailing: Text('₹${tenant.activeBooking!.monthlyRent.toStringAsFixed(0)}/mo'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => RecordPaymentScreen(
                            bookingId: tenant.activeBooking!.id,
                            tenantName: tenant.name,
                            suggestedAmount: tenant.activeBooking!.monthlyRent,
                          ),
                        )),
                        child: const Text('Record Payment'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => CreateInvoiceScreen(
                            bookingId: tenant.activeBooking!.id,
                            tenantName: tenant.name,
                            suggestedAmount: tenant.activeBooking!.monthlyRent,
                          ),
                        )),
                        child: const Text('Create Invoice'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              _infoTile('KYC Status', tenant.kycStatus),
              if (tenant.dateOfBirth != null) _infoTile('Date of Birth', tenant.dateOfBirth!),
              if (tenant.idProofType != null) _infoTile('ID Proof', tenant.idProofType!),
              if (tenant.emergencyContactName != null) _infoTile('Emergency Contact', tenant.emergencyContactName!),
              if (tenant.emergencyContactPhone != null) _infoTile('Emergency Phone', tenant.emergencyContactPhone!),
              if (tenant.permanentAddress != null) _infoTile('Address', tenant.permanentAddress!),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load tenant.'))),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
