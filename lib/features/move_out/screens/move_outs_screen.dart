import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/move_out_request.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/app_toast.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class MoveOutsScreen extends ConsumerStatefulWidget {
  const MoveOutsScreen({super.key});

  @override
  ConsumerState<MoveOutsScreen> createState() => _MoveOutsScreenState();
}

class _MoveOutsScreenState extends ConsumerState<MoveOutsScreen> {
  String? _busyId;

  Future<void> _approve(String id) async {
    setState(() => _busyId = id);
    try {
      await ref.read(moveOutRepositoryProvider).approve(id);
      ref.invalidate(moveOutRequestsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(String id) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Decline move-out'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Reason')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Decline')),
        ],
      ),
    );
    if (reason == null || reason.isEmpty) return;

    setState(() => _busyId = id);
    try {
      await ref.read(moveOutRepositoryProvider).reject(id, reason);
      ref.invalidate(moveOutRequestsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(moveOutRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Move-Out Requests')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(moveOutRequestsProvider.future),
        child: AsyncListView<MoveOutRequest>(
          asyncValue: requestsAsync,
          emptyIcon: LucideIcons.log_out,
          emptyMessage: 'No pending move-out requests.',
          separator: false,
          itemBuilder: (context, request) {
            final isBusy = _busyId == request.id;
            return AppListCard(
              leading: const AppListIcon(icon: LucideIcons.log_out),
              title: request.tenantName,
              subtitle: 'Room ${request.roomNumber} · Requested for ${request.requestedDate ?? '-'}',
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: Icon(LucideIcons.check, color: context.colors.success), onPressed: () => _approve(request.id)),
                        IconButton(icon: Icon(LucideIcons.x, color: context.colors.danger), onPressed: () => _reject(request.id)),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
