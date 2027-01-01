import 'package:flutter/material.dart';
import '../../../shared/ui/hm_core.dart' show HmIcon;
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
import '../../../core/l10n/l10n.dart';

class RoomTransferRequestsScreen extends ConsumerStatefulWidget {
  const RoomTransferRequestsScreen({super.key});

  @override
  ConsumerState<RoomTransferRequestsScreen> createState() => _RoomTransferRequestsScreenState();
}

class _RoomTransferRequestsScreenState extends ConsumerState<RoomTransferRequestsScreen> {
  String? _busyId;

  Future<void> _approve(RoomTransferRequest request) async {
    final providers = context.providers;
    final beds = await ref.read(availableBedsProvider.future);
    if (!mounted) return;
    if (beds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('No available beds to transfer into.'))));
      return;
    }

    final bedId = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(tr('Select destination bed')),
        children: beds
            .map((bed) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, bed.id),
                  child: Text(tr('Room {0} — Bed {1} (₹{2}/mo)', [bed.roomNumber, bed.bedCode, bed.monthlyRent.toStringAsFixed(0)])),
                ))
            .toList(),
      ),
    );
    if (bedId == null) return;

    setState(() => _busyId = request.id);
    try {
      await ref.read(roomTransferRepositoryProvider).approve(request.id, bedId);
      providers.invalidate(roomTransferRequestsProvider);
      providers.invalidate(availableBedsProvider);
      providers.invalidate(bedsProvider);
      providers.invalidate(roomsProvider);
      providers.invalidate(tenantsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(RoomTransferRequest request) async {
    final providers = context.providers;
    setState(() => _busyId = request.id);
    try {
      await ref.read(roomTransferRepositoryProvider).reject(request.id);
      providers.invalidate(roomTransferRequestsProvider);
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
      appBar: AppBar(title: Text(tr('Room Transfer Requests'))),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(roomTransferRequestsProvider.future),
        child: AsyncListView<RoomTransferRequest>(
          asyncValue: requestsAsync,
          emptyIcon: Icons.swap_horiz,
          emptyMessage: tr('No room transfer requests.'),
          separator: false,
          itemBuilder: (context, request) {
            final isBusy = _busyId == request.id;
            return AppListCard(
              leading: const AppListIcon(icon: Icons.swap_horiz),
              title: request.tenantName,
              subtitle: tr('From Room {0}{1}', [request.currentRoomNumber, request.requestedRoomType != null ? ' → ${request.requestedRoomType}' : '']),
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
                      : StatusChip(label: request.statusLabel, color: statusColor(request.status)),
            );
          },
        ),
      ),
    );
  }
}
