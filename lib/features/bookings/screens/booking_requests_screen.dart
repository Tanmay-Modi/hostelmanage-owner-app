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
import '../../../core/l10n/l10n.dart';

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
        title: Text(tr('Reject booking')),
        content: TextField(controller: controller, decoration: InputDecoration(labelText: tr('Reason (optional)'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Cancel'))),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: Text(tr('Reject'))),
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
      appBar: AppBar(title: Text(tr('Booking Requests'))),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(pendingBookingsProvider.future),
        child: AsyncListView<Booking>(
          asyncValue: bookingsAsync,
          emptyIcon: Icons.event_available_outlined,
          emptyMessage: tr('No open booking requests.'),
          separator: false,
          itemBuilder: (context, booking) {
            final isBusy = _busyId == booking.id;
            return AppListCard(
              leading: const AppListIcon(icon: Icons.event_available_outlined),
              title: booking.tenantName,
              subtitle: [
                tr('Room {0}{1} · Check-in {2} · {3}/mo', [booking.roomNumber, booking.bedCode == null ? '' : tr(', bed {0}', [booking.bedCode]), dstr(booking.checkIn), inr(booking.monthlyRent)]),
                switch (booking.status) {
                  'approved' => tr('Approved, waiting for the payment{0}', [booking.holdUntil == null ? '' : tr('. Bed kept until {0}', [dtfmt(DateTime.parse(booking.holdUntil!).toLocal())])]),
                  'payment_submitted' => tr('Payment sent. Check it under Payment verification'),
                  _ => tr('Waiting for your approval'),
                },
              ].join('\n'),
              onTap: booking.status == 'payment_submitted' ? () => hmPush(context, const PaymentVerificationsScreen()) : null,
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (booking.canApprove) IconButton(tooltip: tr('Approve'), icon: const HmIcon('check', color: AppColors.success), onPressed: () => _approve(booking)),
                        if (booking.canReject) IconButton(tooltip: tr('Reject'), icon: const HmIcon('x', color: AppColors.danger), onPressed: () => _reject(booking)),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
