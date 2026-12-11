import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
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
        child: AsyncListView<Tenant>(
          asyncValue: tenantsAsync,
          emptyIcon: Icons.people_outline,
          emptyMessage: 'No tenants yet.',
          separator: false,
          itemBuilder: (context, tenant) => AppListCard(
            leading: const AppListIcon(icon: Icons.people_outline),
            title: tenant.name,
            subtitle: tenant.activeBooking != null ? 'Room ${tenant.activeBooking!.roomNumber}' : tenant.phone ?? tenant.email,
            trailing: Icon(
              tenant.isActive ? Icons.check_circle : Icons.cancel,
              color: tenant.isActive ? AppColors.success : AppColors.textSecondary,
              size: 18,
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TenantDetailScreen(tenantId: tenant.id)),
            ),
          ),
        ),
      ),
    );
  }
}
