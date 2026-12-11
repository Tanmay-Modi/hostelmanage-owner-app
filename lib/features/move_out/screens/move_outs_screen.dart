import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';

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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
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
        child: requestsAsync.when(
          data: (requests) {
            if (requests.isEmpty) {
              return ListView(
                children: const [
                  Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No pending move-out requests.'))),
                ],
              );
            }
            return ListView.separated(
              itemCount: requests.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final request = requests[index];
                final isBusy = _busyId == request.id;
                return ListTile(
                  title: Text(request.tenantName),
                  subtitle: Text('Room ${request.roomNumber} · Requested for ${request.requestedDate ?? '-'}'),
                  trailing: isBusy
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => _approve(request.id)),
                            IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => _reject(request.id)),
                          ],
                        ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Could not load move-out requests: $error')),
        ),
      ),
    );
  }
}
