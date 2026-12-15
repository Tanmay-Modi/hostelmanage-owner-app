import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/gate_pass.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/utils/error_message.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_toast.dart';

final _gatePassDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(gatePassRepositoryProvider).get(id);
});

class GatePassDetailScreen extends ConsumerStatefulWidget {
  const GatePassDetailScreen({super.key, required this.gatePassId});

  final String gatePassId;

  @override
  ConsumerState<GatePassDetailScreen> createState() => _GatePassDetailScreenState();
}

class _GatePassDetailScreenState extends ConsumerState<GatePassDetailScreen> {
  bool _busy = false;

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(_gatePassDetailProvider(widget.gatePassId));
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _promptAndReject() async {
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
    await _runAction(() => ref.read(gatePassRepositoryProvider).reject(widget.gatePassId, remark));
  }

  @override
  Widget build(BuildContext context) {
    final gatePassAsync = ref.watch(_gatePassDetailProvider(widget.gatePassId));

    return Scaffold(
      appBar: AppBar(title: const Text('Gate Pass')),
      body: gatePassAsync.when(
        data: (gatePass) => _buildBody(context, gatePass),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load gate pass.'))),
      ),
    );
  }

  Widget _buildBody(BuildContext context, GatePass gatePass) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(gatePass.tenantName, style: Theme.of(context).textTheme.titleLarge),
            StatusChip(label: gatePass.statusLabel, color: statusColor(context, gatePass.status)),
          ],
        ),
        const SizedBox(height: 4),
        Text('${gatePass.typeLabel} · Room ${gatePass.roomNumber}', style: TextStyle(color: context.colors.textSecondary)),
        const SizedBox(height: 16),
        if (gatePass.reason != null) _infoRow('Reason', gatePass.reason!),
        _infoRow('Exit', '${gatePass.exitDate} ${gatePass.exitTime}'),
        if (gatePass.expectedReturnDate != null)
          _infoRow('Expected return', '${gatePass.expectedReturnDate} ${gatePass.expectedReturnTime ?? ''}'),
        if (gatePass.phoneNumber != null) _infoRow('Phone', gatePass.phoneNumber!),
        if (gatePass.remarks != null) _infoRow('Remark', gatePass.remarks!),
        const SizedBox(height: 24),
        if (_busy) const Center(child: CircularProgressIndicator()) else _buildActions(gatePass),
        const SizedBox(height: 24),
        if (gatePass.history.isNotEmpty) ...[
          Text('History', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...gatePass.history.map((h) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text('${h.status} — ${h.performedBy ?? ''} (${h.createdAt})', style: const TextStyle(fontSize: 13)),
              )),
        ],
      ],
    );
  }

  Widget _buildActions(GatePass gatePass) {
    switch (gatePass.status) {
      case 'pending':
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => _runAction(() => ref.read(gatePassRepositoryProvider).approve(widget.gatePassId)),
                child: const Text('Approve'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(onPressed: _promptAndReject, child: const Text('Reject')),
            ),
          ],
        );
      case 'approved':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _runAction(() => ref.read(gatePassRepositoryProvider).checkout(widget.gatePassId)),
            child: const Text('Check Out'),
          ),
        );
      case 'checked_out':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _runAction(() => ref.read(gatePassRepositoryProvider).checkin(widget.gatePassId)),
            child: const Text('Check In'),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: TextStyle(color: context.colors.textSecondary))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
