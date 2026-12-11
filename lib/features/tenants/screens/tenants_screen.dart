import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import 'add_edit_tenant_screen.dart';
import 'tenant_detail_screen.dart';

class TenantsScreen extends ConsumerWidget {
  const TenantsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenantsAsync = ref.watch(tenantsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tenants')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddEditTenantScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(tenantsProvider.future),
        child: tenantsAsync.when(
          data: (tenants) {
            if (tenants.isEmpty) {
              return ListView(
                children: const [
                  Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No tenants yet.'))),
                ],
              );
            }
            return ListView.separated(
              itemCount: tenants.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final tenant = tenants[index];
                return ListTile(
                  title: Text(tenant.name),
                  subtitle: Text(
                    tenant.activeBooking != null ? 'Room ${tenant.activeBooking!.roomNumber}' : tenant.phone ?? tenant.email,
                  ),
                  trailing: Icon(
                    tenant.isActive ? Icons.check_circle : Icons.cancel,
                    color: tenant.isActive ? Colors.green : Colors.grey,
                    size: 18,
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TenantDetailScreen(tenantId: tenant.id)),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Could not load tenants: $error')),
        ),
      ),
    );
  }
}
