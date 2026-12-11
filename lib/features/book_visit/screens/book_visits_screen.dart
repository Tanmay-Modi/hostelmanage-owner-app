import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/visit_booking.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';

class BookVisitsScreen extends ConsumerStatefulWidget {
  const BookVisitsScreen({super.key});

  @override
  ConsumerState<BookVisitsScreen> createState() => _BookVisitsScreenState();
}

class _BookVisitsScreenState extends ConsumerState<BookVisitsScreen> {
  String? _busyId;

  Future<void> _showCreateDialog() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final dateController = TextEditingController(text: DateTime.now().toIso8601String().split('T').first);
    final timeController = TextEditingController(text: '10:00');

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Schedule Visit'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Visitor name')),
              const SizedBox(height: 8),
              TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile number')),
              const SizedBox(height: 8),
              TextField(
                controller: dateController,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Visit date'),
                onTap: () async {
                  final picked = await showDatePicker(context: ctx, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2100));
                  if (picked != null) dateController.text = picked.toIso8601String().split('T').first;
                },
              ),
              const SizedBox(height: 8),
              TextField(controller: timeController, decoration: const InputDecoration(labelText: 'Visit time (HH:mm)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              try {
                final propertyId = await ref.read(myFirstPropertyIdProvider.future);
                if (propertyId == null) return;
                await ref.read(visitBookingRepositoryProvider).create(
                      propertyId: propertyId,
                      visitorName: nameController.text.trim(),
                      mobileNumber: phoneController.text.trim(),
                      visitDate: dateController.text.trim(),
                      visitTime: timeController.text.trim(),
                    );
                if (ctx.mounted) Navigator.pop(ctx, true);
              } on ApiException catch (e) {
                if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(e.displayMessage)));
              }
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    );

    if (created == true) ref.invalidate(bookVisitsProvider);
  }

  Future<void> _runAction(String id, Future<void> Function() action) async {
    setState(() => _busyId = id);
    try {
      await action();
      ref.invalidate(bookVisitsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visitsAsync = ref.watch(bookVisitsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Visit Bookings')),
      floatingActionButton: FloatingActionButton(onPressed: _showCreateDialog, child: const Icon(Icons.add)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(bookVisitsProvider.future),
        child: AsyncListView<VisitBooking>(
          asyncValue: visitsAsync,
          emptyIcon: Icons.event_outlined,
          emptyMessage: 'No visits scheduled yet. Tap + to schedule one.',
          itemBuilder: (context, visit) {
            final isBusy = _busyId == visit.id;
            return ListTile(
              title: Text(visit.visitorName),
              subtitle: Text('${visit.mobileNumber} · ${visit.visitDate} ${visit.visitTime}'),
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : _buildActions(visit),
            );
          },
        ),
      ),
    );
  }

  Widget _buildActions(VisitBooking visit) {
    switch (visit.status) {
      case 'pending':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).approve(visit.id))),
            IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).reject(visit.id))),
          ],
        );
      case 'approved':
        return TextButton(
          onPressed: () => _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).complete(visit.id)),
          child: const Text('Mark Completed'),
        );
      default:
        return StatusChip(label: visit.status, color: statusColor(visit.status));
    }
  }
}
