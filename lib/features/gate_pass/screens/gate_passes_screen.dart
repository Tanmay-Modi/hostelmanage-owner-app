import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/gate_pass.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/avatar_circle.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/icon_tile.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../staff/screens/qr_scanner_screen.dart';
import 'gate_pass_detail_screen.dart';

class GatePassesScreen extends ConsumerStatefulWidget {
  const GatePassesScreen({super.key});

  @override
  ConsumerState<GatePassesScreen> createState() => _GatePassesScreenState();
}

class _GatePassesScreenState extends ConsumerState<GatePassesScreen> {
  String? _busyId;

  Future<void> _approve(GatePass gatePass) async {
    setState(() => _busyId = gatePass.id);
    try {
      await ref.read(gatePassRepositoryProvider).approve(gatePass.id);
      ref.invalidate(gatePassesProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(GatePass gatePass) async {
    final controller = TextEditingController();
    final remark = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject gate pass'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Reason')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Reject')),
        ],
      ),
    );
    if (remark == null || remark.isEmpty) return;

    setState(() => _busyId = gatePass.id);
    try {
      await ref.read(gatePassRepositoryProvider).reject(gatePass.id, remark);
      ref.invalidate(gatePassesProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gatePassesAsync = ref.watch(gatePassesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gate Pass'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.scan_line),
            tooltip: 'Scan Gate Pass',
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => QrScannerScreen(source: ref.read(ownerGatePassScanRepositoryProvider))))
                .then((_) => ref.invalidate(gatePassesProvider)),
          ),
        ],
      ),
      body: gatePassesAsync.when(
        data: (gatePasses) {
          if (gatePasses.isEmpty) {
            return const EmptyState(icon: LucideIcons.qr_code, message: 'No gate pass requests yet.');
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(gatePassesProvider),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: gatePasses.length,
              itemBuilder: (context, index) {
                final gatePass = gatePasses[index];
                if (gatePass.status == 'pending') {
                  return _PendingGatePassCard(
                    gatePass: gatePass,
                    busy: _busyId == gatePass.id,
                    onApprove: () => _approve(gatePass),
                    onReject: () => _reject(gatePass),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => GatePassDetailScreen(gatePassId: gatePass.id)))
                        .then((_) => ref.invalidate(gatePassesProvider)),
                  );
                }
                return AppListCard(
                  leading: const IconTile(icon: LucideIcons.qr_code, tileColor: TileColor.amber),
                  title: '${gatePass.tenantName} · ${gatePass.typeLabel}',
                  subtitle: 'Room ${gatePass.roomNumber} · ${gatePass.exitDate} ${gatePass.exitTime}',
                  trailing: StatusChip(label: gatePass.statusLabel, color: statusColor(context, gatePass.status)),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => GatePassDetailScreen(gatePassId: gatePass.id)))
                      .then((_) => ref.invalidate(gatePassesProvider)),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(icon: LucideIcons.qr_code, message: friendlyErrorMessage(error, 'Could not load gate pass requests.')),
      ),
    );
  }
}

class _PendingGatePassCard extends StatelessWidget {
  const _PendingGatePassCard({
    required this.gatePass,
    required this.busy,
    required this.onApprove,
    required this.onReject,
    required this.onTap,
  });

  final GatePass gatePass;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: context.shadows.card,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AvatarCircle(name: gatePass.tenantName),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(gatePass.tenantName, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('Room ${gatePass.roomNumber} · ${gatePass.typeLabel}', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                StatusChip(label: gatePass.statusLabel, color: statusColor(context, gatePass.status)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(LucideIcons.clock, size: 14, color: colors.textSecondary),
                const SizedBox(width: 4),
                Text('${gatePass.exitDate} ${gatePass.exitTime}', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
              ],
            ),
            if (gatePass.reason != null && gatePass.reason!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('"${gatePass.reason}"', style: TextStyle(fontStyle: FontStyle.italic, color: colors.textSecondary)),
            ],
            const SizedBox(height: AppSpacing.md),
            if (busy)
              const Center(child: CircularProgressIndicator())
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(foregroundColor: colors.danger, side: BorderSide(color: colors.dangerSoft)),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onApprove,
                      style: ElevatedButton.styleFrom(backgroundColor: colors.success),
                      child: const Text('Approve'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
