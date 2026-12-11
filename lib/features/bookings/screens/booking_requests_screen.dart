import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/booking.dart';
import '../../../shared/widgets/empty_state.dart';

class BookingRequestsScreen extends ConsumerStatefulWidget {
  const BookingRequestsScreen({super.key});

  @override
  ConsumerState<BookingRequestsScreen> createState() => _BookingRequestsScreenState();
}

class _BookingRequestsScreenState extends ConsumerState<BookingRequestsScreen> {
  String? _busyId;

  Future<void> _approve(Booking booking) async {
    setState(() => _busyId = booking.id);
    try {
      await ref.read(bookingRepositoryProvider).approve(booking.id);
      ref.invalidate(pendingBookingsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(Booking booking) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject booking'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Reason (optional)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Reject')),
        ],
      ),
    );
    if (reason == null) return;

    setState(() => _busyId = booking.id);
    try {
      await ref.read(bookingRepositoryProvider).reject(booking.id, reason: reason.isEmpty ? null : reason);
      ref.invalidate(pendingBookingsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(pendingBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Requests')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(pendingBookingsProvider.future),
        child: AsyncListView<Booking>(
          asyncValue: bookingsAsync,
          emptyIcon: Icons.event_available_outlined,
          emptyMessage: 'No pending booking requests.',
          itemBuilder: (context, booking) {
            final isBusy = _busyId == booking.id;
            return ListTile(
              title: Text(booking.tenantName),
              subtitle: Text('Room ${booking.roomNumber} · Check-in ${booking.checkIn} · ₹${booking.monthlyRent.toStringAsFixed(0)}/mo'),
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.check, color: Colors.green), onPressed: () => _approve(booking)),
                        IconButton(icon: const Icon(Icons.close, color: Colors.red), onPressed: () => _reject(booking)),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
