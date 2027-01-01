import 'package:flutter/material.dart';
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/leave_request.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../core/l10n/l10n.dart';

class LeaveRequestsScreen extends StatelessWidget {
  const LeaveRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('Leave Requests')),
          bottom: TabBar(tabs: [Tab(text: tr('Tenant')), Tab(text: tr('Staff'))]),
        ),
        body: const TabBarView(children: [_TenantLeaveTab(), _StaffLeaveTab()]),
      ),
    );
  }
}

class _TenantLeaveTab extends ConsumerStatefulWidget {
  const _TenantLeaveTab();

  @override
  ConsumerState<_TenantLeaveTab> createState() => _TenantLeaveTabState();
}

class _TenantLeaveTabState extends ConsumerState<_TenantLeaveTab> {
  String? _busyId;

  Future<void> _approve(LeaveRequest request) async {
    final providers = context.providers;
    setState(() => _busyId = request.id);
    try {
      await ref.read(leaveRepositoryProvider).approveTenant(request.id);
      providers.invalidate(tenantLeaveRequestsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(LeaveRequest request) async {
    final providers = context.providers;
    setState(() => _busyId = request.id);
    try {
      await ref.read(leaveRepositoryProvider).rejectTenant(request.id);
      providers.invalidate(tenantLeaveRequestsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final leavesAsync = ref.watch(tenantLeaveRequestsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(tenantLeaveRequestsProvider.future),
      child: AsyncListView<LeaveRequest>(
        asyncValue: leavesAsync,
        emptyIcon: Icons.event_busy_outlined,
        emptyMessage: tr('No tenant leave requests.'),
        separator: false,
        itemBuilder: (context, request) {
          final isBusy = _busyId == request.id;
          return AppListCard(
            leading: const AppListIcon(icon: Icons.event_busy_outlined),
            title: request.name,
            subtitle: '${request.fromDate} → ${request.toDate} (${request.totalDays}d) · ${request.reason}',
            trailing: isBusy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : request.status == 'pending'
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const HmIcon('check', color: AppColors.success), onPressed: () => _approve(request)),
                          IconButton(icon: const HmIcon('x', color: AppColors.danger), onPressed: () => _reject(request)),
                        ],
                      )
                    : StatusChip(label: request.status, color: statusColor(request.status)),
          );
        },
      ),
    );
  }
}

class _StaffLeaveTab extends ConsumerStatefulWidget {
  const _StaffLeaveTab();

  @override
  ConsumerState<_StaffLeaveTab> createState() => _StaffLeaveTabState();
}

class _StaffLeaveTabState extends ConsumerState<_StaffLeaveTab> {
  String? _busyId;

  Future<void> _approve(LeaveRequest request) async {
    final providers = context.providers;
    setState(() => _busyId = request.id);
    try {
      await ref.read(leaveRepositoryProvider).approveStaff(request.id);
      providers.invalidate(staffLeaveRequestsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(LeaveRequest request) async {
    final providers = context.providers;
    final controller = TextEditingController();
    final comment = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Reject leave request')),
        content: TextField(controller: controller, decoration: InputDecoration(labelText: tr('Comment'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(tr('Reject'))),
        ],
      ),
    );
    if (comment == null || comment.isEmpty) return;

    setState(() => _busyId = request.id);
    try {
      await ref.read(leaveRepositoryProvider).rejectStaff(request.id, comment);
      providers.invalidate(staffLeaveRequestsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final leavesAsync = ref.watch(staffLeaveRequestsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(staffLeaveRequestsProvider.future),
      child: AsyncListView<LeaveRequest>(
        asyncValue: leavesAsync,
        emptyIcon: Icons.event_busy_outlined,
        emptyMessage: tr('No staff leave requests.'),
        separator: false,
        itemBuilder: (context, request) {
          final isBusy = _busyId == request.id;
          return AppListCard(
            leading: const AppListIcon(icon: Icons.event_busy_outlined),
            title: request.name,
            subtitle: '${request.fromDate} → ${request.toDate} (${request.totalDays}d) · ${request.reason}',
            trailing: isBusy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : request.status == 'pending'
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const HmIcon('check', color: AppColors.success), onPressed: () => _approve(request)),
                          IconButton(icon: const HmIcon('x', color: AppColors.danger), onPressed: () => _reject(request)),
                        ],
                      )
                    : StatusChip(label: request.status, color: statusColor(request.status)),
          );
        },
      ),
    );
  }
}
