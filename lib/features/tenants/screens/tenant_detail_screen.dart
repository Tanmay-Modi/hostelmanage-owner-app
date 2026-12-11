import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';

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
      appBar: AppBar(title: const Text('Tenant')),
      body: tenantAsync.when(
        data: (tenant) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(tenant.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(tenant.email, style: const TextStyle(color: Colors.grey)),
              if (tenant.phone != null) Text(tenant.phone!, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              if (tenant.activeBooking != null) ...[
                Card(
                  child: ListTile(
                    title: Text('Room ${tenant.activeBooking!.roomNumber}'),
                    subtitle: Text('Checked in ${tenant.activeBooking!.checkIn}'),
                    trailing: Text('₹${tenant.activeBooking!.monthlyRent.toStringAsFixed(0)}/mo'),
                  ),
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
        error: (error, _) => Center(child: Text('Could not load tenant: $error')),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
