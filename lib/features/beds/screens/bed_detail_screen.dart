import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/widgets/status_chip.dart';

final _bedDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(bedRepositoryProvider).get(id);
});

class BedDetailScreen extends ConsumerStatefulWidget {
  const BedDetailScreen({super.key, required this.bedId});

  final String bedId;

  @override
  ConsumerState<BedDetailScreen> createState() => _BedDetailScreenState();
}

class _BedDetailScreenState extends ConsumerState<BedDetailScreen> {
  bool _busy = false;

  void _refresh() => ref.invalidate(_bedDetailProvider(widget.bedId));

  Future<void> _assign() async {
    final tenants = await ref.read(tenantsProvider.future);
    final unassigned = tenants.where((t) => !t.hasBooking).toList();
    if (!mounted) return;
    if (unassigned.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No unassigned tenants available.')));
      return;
    }

    final tenant = await showDialog<Tenant>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Assign tenant'),
        children: unassigned
            .map((t) => SimpleDialogOption(onPressed: () => Navigator.pop(ctx, t), child: Text(t.name)))
            .toList(),
      ),
    );
    if (tenant == null) return;

    setState(() => _busy = true);
    try {
      await ref.read(bedRepositoryProvider).assign(widget.bedId, tenant.id);
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _vacate() async {
    setState(() => _busy = true);
    try {
      await ref.read(bedRepositoryProvider).vacate(widget.bedId);
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _transfer() async {
    final beds = await ref.read(availableBedsProvider.future);
    if (!mounted) return;
    if (beds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No available beds to transfer into.')));
      return;
    }

    final newBedId = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Transfer to bed'),
        children: beds
            .map((b) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, b.id),
                  child: Text('Room ${b.roomNumber} — Bed ${b.bedCode}'),
                ))
            .toList(),
      ),
    );
    if (newBedId == null) return;

    setState(() => _busy = true);
    try {
      await ref.read(bedRepositoryProvider).transfer(widget.bedId, newBedId);
      ref.invalidate(availableBedsProvider);
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bedAsync = ref.watch(_bedDetailProvider(widget.bedId));

    return Scaffold(
      appBar: AppBar(title: const Text('Bed Detail')),
      body: bedAsync.when(
        data: (bed) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Room ${bed.roomNumber} — Bed ${bed.bedCode}', style: Theme.of(context).textTheme.titleLarge),
                  StatusChip(label: bed.status ?? '', color: statusColor(bed.status ?? '')),
                ],
              ),
              const SizedBox(height: 8),
              Text('₹${bed.monthlyRent.toStringAsFixed(0)}/mo', style: const TextStyle(color: Colors.grey)),
              if (bed.activeTenantName != null) ...[
                const SizedBox(height: 16),
                Card(child: ListTile(title: const Text('Current tenant'), subtitle: Text(bed.activeTenantName!))),
              ],
              const SizedBox(height: 24),
              if (_busy)
                const Center(child: CircularProgressIndicator())
              else if (bed.status == 'available')
                ElevatedButton(onPressed: _assign, child: const Text('Assign Tenant'))
              else if (bed.status == 'occupied') ...[
                ElevatedButton(onPressed: _transfer, child: const Text('Transfer to Another Bed')),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: _vacate, child: const Text('Vacate')),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Could not load bed: $error')),
      ),
    );
  }
}
