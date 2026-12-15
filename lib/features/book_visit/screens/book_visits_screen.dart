import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/visit_booking.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'book_visit_form_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../shared/widgets/app_toast.dart';

class BookVisitsScreen extends ConsumerStatefulWidget {
  const BookVisitsScreen({super.key});

  @override
  ConsumerState<BookVisitsScreen> createState() => _BookVisitsScreenState();
}

class _BookVisitsScreenState extends ConsumerState<BookVisitsScreen> {
  String? _busyId;

  Future<void> _openForm() async {
    final created = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const BookVisitFormScreen()));
    if (created == true) ref.invalidate(bookVisitsProvider);
  }

  Future<void> _runAction(String id, Future<void> Function() action) async {
    setState(() => _busyId = id);
    try {
      await action();
      ref.invalidate(bookVisitsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _confirmReject(VisitBooking visit) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Reject this visit booking?',
      message: '${visit.visitorName}\'s visit request will be rejected.',
      confirmLabel: 'Reject',
    );
    if (!confirmed) return;
    await _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).reject(visit.id));
  }

  @override
  Widget build(BuildContext context) {
    final visitsAsync = ref.watch(bookVisitsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Visit Bookings')),
      floatingActionButton: FloatingActionButton(onPressed: _openForm, child: const Icon(LucideIcons.plus)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(bookVisitsProvider.future),
        child: AsyncListView<VisitBooking>(
          asyncValue: visitsAsync,
          emptyIcon: LucideIcons.calendar,
          emptyMessage: 'No visits scheduled yet. Tap + to schedule one.',
          separator: false,
          itemBuilder: (context, visit) {
            final isBusy = _busyId == visit.id;
            return AppListCard(
              leading: const AppListIcon(icon: LucideIcons.calendar),
              title: visit.visitorName,
              subtitle: '${visit.mobileNumber} · ${visit.visitDate} ${visit.visitTime}',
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
    final colors = context.colors;
    switch (visit.status) {
      case 'pending':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: Icon(LucideIcons.check, color: colors.success), onPressed: () => _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).approve(visit.id))),
            IconButton(icon: Icon(LucideIcons.x, color: colors.danger), onPressed: () => _confirmReject(visit)),
          ],
        );
      case 'approved':
        return TextButton(
          onPressed: () => _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).complete(visit.id)),
          child: const Text('Mark Completed'),
        );
      default:
        return StatusChip(label: visit.status, color: statusColor(context, visit.status));
    }
  }
}
