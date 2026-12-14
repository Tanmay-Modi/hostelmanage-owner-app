import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/room_transfer_request.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/utils/error_message.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class RoomTransferRequestsScreen extends ConsumerStatefulWidget {
  const RoomTransferRequestsScreen({super.key});

  @override
  ConsumerState<RoomTransferRequestsScreen> createState() => _RoomTransferRequestsScreenState();
}

class _RoomTransferRequestsScreenState extends ConsumerState<RoomTransferRequestsScreen> {
  String? _busyId;

  Future<void> _approve(RoomTransferRequest request) async {
    List<Bed> beds;
    try {
      beds = await ref.read(availableBedsProvider.future);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyErrorMessage(e, 'Could not load available beds.'))));
      return;
    }
    if (!mounted) return;
    if (beds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No available beds to transfer into.')));
      return;
    }

    final bedId = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Select destination bed'),
        children: beds
            .map((bed) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, bed.id),
                  child: Text('Room ${bed.roomNumber} — Bed ${bed.bedCode} (₹${bed.monthlyRent.toStringAsFixed(0)}/mo)'),
                ))
            .toList(),
      ),
    );
    if (bedId == null) return;

    setState(() => _busyId = request.id);
    try {
      await ref.read(roomTransferRepositoryProvider).approve(request.id, bedId);
      ref.invalidate(roomTransferRequestsProvider);
      ref.invalidate(availableBedsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(RoomTransferRequest request) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Reject this transfer request?',
      message: '${request.tenantName}\'s room transfer request will be rejected.',
      confirmLabel: 'Reject',
    );
    if (!confirmed) return;

    setState(() => _busyId = request.id);
    try {
      await ref.read(roomTransferRepositoryProvider).reject(request.id);
      ref.invalidate(roomTransferRequestsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final requestsAsync = ref.watch(roomTransferRequestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Room Transfer Requests')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(roomTransferRequestsProvider.future),
        child: AsyncListView<RoomTransferRequest>(
          asyncValue: requestsAsync,
          emptyIcon: LucideIcons.arrow_left_right,
          emptyMessage: 'No room transfer requests.',
          separator: false,
          itemBuilder: (context, request) {
            final isBusy = _busyId == request.id;
            return AppListCard(
              leading: const AppListIcon(icon: LucideIcons.arrow_left_right),
              title: request.tenantName,
              subtitle: 'From Room ${request.currentRoomNumber}${request.requestedRoomType != null ? ' → ${request.requestedRoomType}' : ''}',
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : request.status == 'pending'
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(LucideIcons.check, color: AppColors.success), onPressed: () => _approve(request)),
                            IconButton(icon: const Icon(LucideIcons.x, color: AppColors.danger), onPressed: () => _reject(request)),
                          ],
                        )
                      : StatusChip(label: request.statusLabel, color: statusColor(request.status)),
            );
          },
        ),
      ),
    );
  }
}
