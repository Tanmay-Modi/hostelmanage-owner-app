import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/visitor_request.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../core/l10n/l10n.dart';

class VisitorRequestDetailScreen extends ConsumerStatefulWidget {
  const VisitorRequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<VisitorRequestDetailScreen> createState() => _VisitorRequestDetailScreenState();
}

class _VisitorRequestDetailScreenState extends ConsumerState<VisitorRequestDetailScreen> {
  VisitorRequest? _request;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _request = await ref.read(visitorRequestRepositoryProvider).get(widget.requestId);
    } on ApiException {
      _request = null;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _runAction(Future<VisitorRequest> Function() action) async {
    setState(() => _busy = true);
    try {
      _request = await action();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _promptAndReject() async {
    final controller = TextEditingController();
    final remark = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Reject visitor request')),
        content: TextField(controller: controller, decoration: InputDecoration(labelText: tr('Reason'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(tr('Reject'))),
        ],
      ),
    );
    if (remark == null || remark.isEmpty) return;
    await _runAction(() => ref.read(visitorRequestRepositoryProvider).reject(widget.requestId, remark));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(appBar: AppBar(title: Text(tr('Visitor Request'))), body: const Center(child: CircularProgressIndicator()));
    }

    final request = _request;
    if (request == null) {
      return Scaffold(appBar: AppBar(title: Text(tr('Visitor Request'))), body: Center(child: Text(tr('Not found.'))));
    }

    return Scaffold(
      appBar: AppBar(title: Text(tr('Visitor Request'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(request.visitorName, style: Theme.of(context).textTheme.titleLarge),
              StatusChip(label: request.status, color: statusColor(request.status)),
            ],
          ),
          const SizedBox(height: 4),
          Text(tr('Visiting {0}{1}', [request.tenantName, request.roomNumber != null ? tr(' · Room {0}', [request.roomNumber]) : '']),
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          _infoRow(tr('Phone'), request.visitorPhone),
          _infoRow(tr('Relationship'), request.relationship),
          _infoRow(tr('Visitors'), '${request.visitorCount}'),
          _infoRow(tr('Purpose'), request.purpose),
          _infoRow(tr('Visit'), '${request.visitDate}, ${request.arrivalTime} - ${request.departureTime}'),
          if (request.passNumber != null) _infoRow(tr('Pass number'), request.passNumber!),
          if (request.remarks != null) _infoRow(tr('Remark'), request.remarks!),
          const SizedBox(height: 24),
          if (_busy) const Center(child: CircularProgressIndicator()) else _buildActions(request),
        ],
      ),
    );
  }

  Widget _buildActions(VisitorRequest request) {
    switch (request.status) {
      case 'pending':
        return Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () => _runAction(() => ref.read(visitorRequestRepositoryProvider).approve(widget.requestId)),
                child: Text(tr('Approve')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: OutlinedButton(onPressed: _promptAndReject, child: Text(tr('Reject')))),
          ],
        );
      case 'approved':
        return Row(children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () => _runAction(() => ref.read(visitorRequestRepositoryProvider).checkin(widget.requestId)),
              child: Text(tr('Check In')),
            ),
          ),
          const SizedBox(width: 12),
          // Approved by the tenant or by mistake: the owner can still refuse.
          Expanded(child: OutlinedButton(onPressed: _promptAndReject, child: Text(tr('Reject')))),
        ]);
      case 'checked_in':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _runAction(() => ref.read(visitorRequestRepositoryProvider).checkout(widget.requestId)),
            child: Text(tr('Check Out')),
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
          SizedBox(width: 130, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
