import 'package:flutter/material.dart';
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/move_out_request.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../tenants/screens/check_out_screen.dart';
import '../../../core/l10n/l10n.dart';

class MoveOutsScreen extends ConsumerStatefulWidget {
  const MoveOutsScreen({super.key});

  @override
  ConsumerState<MoveOutsScreen> createState() => _MoveOutsScreenState();
}

class _MoveOutsScreenState extends ConsumerState<MoveOutsScreen> {
  String? _busyId;

  Future<void> _approve(MoveOutRequest request) =>
      checkOutFlow(context, bookingId: request.id, tenantId: request.tenantId, tenantName: request.tenantName, roomNumber: request.roomNumber, moveOutRequest: true);

  Future<void> _reject(String id) async {
    final providers = context.providers;
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Decline move-out')),
        content: TextField(controller: controller, decoration: InputDecoration(labelText: tr('Reason'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(tr('Decline'))),
        ],
      ),
    );
    if (reason == null || reason.isEmpty) return;

    setState(() => _busyId = id);
    try {
      await ref.read(moveOutRepositoryProvider).reject(id, reason);
      providers.invalidate(moveOutRequestsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(moveOutRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Move-Out Requests'))),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(moveOutRequestsProvider.future),
        child: AsyncListView<MoveOutRequest>(
          asyncValue: requestsAsync,
          emptyIcon: Icons.logout_outlined,
          emptyMessage: tr('No pending move-out requests.'),
          separator: false,
          itemBuilder: (context, request) {
            final isBusy = _busyId == request.id;
            return AppListCard(
              leading: const AppListIcon(icon: Icons.logout_outlined),
              title: request.tenantName,
              subtitle: tr('Room {0} · Requested for {1}', [request.roomNumber, request.requestedDate ?? '-']),
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const HmIcon('check', color: AppColors.success), onPressed: () => _approve(request)),
                        IconButton(icon: const HmIcon('x', color: AppColors.danger), onPressed: () => _reject(request.id)),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
