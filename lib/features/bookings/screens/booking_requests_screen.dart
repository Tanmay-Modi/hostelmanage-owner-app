import 'package:flutter/material.dart';
import '../../payment_verification/screens/payment_verifications_screen.dart';
import '../../../shared/ui/ui.dart' hide EmptyState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/booking.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';

class BookingRequestsScreen extends ConsumerStatefulWidget {
  const BookingRequestsScreen({super.key});

  @override
  ConsumerState<BookingRequestsScreen> createState() => _BookingRequestsScreenState();
}

class _BookingRequestsScreenState extends ConsumerState<BookingRequestsScreen> {
  String? _busyId;

  Future<void> _approve(Booking booking) async {
    final providers = context.providers;
    setState(() => _busyId = booking.id);
    try {
      await ref.read(bookingRepositoryProvider).approve(booking.id);
      providers.invalidate(pendingBookingsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _reject(Booking booking) async {
    final providers = context.providers;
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
      providers.invalidate(pendingBookingsProvider);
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
          emptyMessage: 'No open booking requests.',
          separator: false,
          itemBuilder: (context, booking) {
            final isBusy = _busyId == booking.id;
            return AppListCard(
              leading: const AppListIcon(icon: Icons.event_available_outlined),
              title: booking.tenantName,
              subtitle: [
                'Room ${booking.roomNumber}${booking.bedCode == null ? '' : ', bed ${booking.bedCode}'} · Check-in ${dstr(booking.checkIn)} · ${inr(booking.monthlyRent)}/mo',
                switch (booking.status) {
                  'approved' => 'Approved, waiting for the payment${booking.holdUntil == null ? '' : '. Bed kept until ${dtfmt(DateTime.parse(booking.holdUntil!).toLocal())}'}',
                  'payment_submitted' => 'Payment sent. Check it under Payment verification',
                  _ => 'Waiting for your approval',
                },
              ].join('\n'),
              onTap: booking.status == 'payment_submitted' ? () => hmPush(context, const PaymentVerificationsScreen()) : null,
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (booking.canApprove) IconButton(tooltip: 'Approve', icon: const HmIcon('check', color: AppColors.success), onPressed: () => _approve(booking)),
                        if (booking.canReject) IconButton(tooltip: 'Reject', icon: const HmIcon('x', color: AppColors.danger), onPressed: () => _reject(booking)),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
