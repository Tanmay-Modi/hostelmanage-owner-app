import 'package:flutter/material.dart';
import '../../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import '../../../shared/ui/hm_core.dart' show HmIcon;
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
import '../../../core/l10n/l10n.dart';

class BookVisitsScreen extends ConsumerStatefulWidget {
  const BookVisitsScreen({super.key});

  @override
  ConsumerState<BookVisitsScreen> createState() => _BookVisitsScreenState();
}

class _BookVisitsScreenState extends ConsumerState<BookVisitsScreen> {
  String? _busyId;

  Future<void> _openForm() async {
    final providers = context.providers;
    final created = await Navigator.of(context).push<bool>(HmPageRoute(hideTabBar: true, builder: (_) => const BookVisitFormScreen()));
    if (created == true) providers.invalidate(bookVisitsProvider);
  }

  Future<void> _runAction(String id, Future<void> Function() action) async {
    final providers = context.providers;
    setState(() => _busyId = id);
    try {
      await action();
      providers.invalidate(bookVisitsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.displayMessage)));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _confirmReject(VisitBooking visit) async {
    final confirmed = await confirmDelete(
      context,
      title: tr('Reject this visit booking?'),
      message: tr('{0}\'s visit request will be rejected.', [visit.visitorName]),
      confirmLabel: tr('Reject'),
    );
    if (!confirmed) return;
    await _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).reject(visit.id));
  }

  @override
  Widget build(BuildContext context) {
    final visitsAsync = ref.watch(bookVisitsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Visit Bookings'))),
      floatingActionButton: FloatingActionButton(onPressed: _openForm, child: const HmIcon('plus')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(bookVisitsProvider.future),
        child: AsyncListView<VisitBooking>(
          asyncValue: visitsAsync,
          emptyIcon: Icons.event_outlined,
          emptyMessage: tr('No visits scheduled yet. Tap + to schedule one.'),
          separator: false,
          itemBuilder: (context, visit) {
            final isBusy = _busyId == visit.id;
            return AppListCard(
              leading: const AppListIcon(icon: Icons.event_outlined),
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
    switch (visit.status) {
      case 'pending':
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const HmIcon('check', color: AppColors.success), onPressed: () => _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).approve(visit.id))),
            IconButton(icon: const HmIcon('x', color: AppColors.danger), onPressed: () => _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).reject(visit.id))),
          ],
        );
      case 'approved':
        return TextButton(
          onPressed: () => _runAction(visit.id, () => ref.read(visitBookingRepositoryProvider).complete(visit.id)),
          child: Text(tr('Mark Completed')),
        );
      default:
        return StatusChip(label: visit.status, color: statusColor(visit.status));
    }
  }
}
