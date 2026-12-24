import 'package:flutter/material.dart';
import '../../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/repositories/ac_meter_repository.dart';
import '../../../data/models/ac_meter.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'ac_meter_form_screen.dart';

class AcMetersScreen extends ConsumerWidget {
  const AcMetersScreen({super.key});

  Future<void> _openForm(BuildContext context, WidgetRef ref, {AcMeter? existing}) async {
    final providers = context.providers;
    final saved = await Navigator.of(context).push<bool>(
      HmPageRoute(hideTabBar: true, builder: (_) => AcMeterFormScreen(existing: existing)),
    );
    if (saved == true) providers.invalidate(acMetersProvider);
  }

  /// A reading that is on a bill can't be changed: the server says what to do
  /// first, which takes a while to read.
  Future<void> _change(BuildContext context, Future<void> Function(AcMeterRepository) change) async {
    final providers = context.providers;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await change(providers.read(acMeterRepositoryProvider));
      providers.invalidate(acMetersProvider);
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.displayMessage), duration: const Duration(seconds: 8)));
    }
  }

  Future<void> _delete(BuildContext context, AcMeter meter) async {
    final confirmed = await confirmDelete(context, title: 'Delete this meter reading?');
    if (confirmed && context.mounted) await _change(context, (meters) => meters.delete(meter.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metersAsync = ref.watch(acMetersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AC Meters')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const HmIcon('plus'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(acMetersProvider.future),
        child: AsyncListView<AcMeter>(
          asyncValue: metersAsync,
          emptyIcon: Icons.ac_unit_outlined,
          emptyMessage: 'No AC meter readings yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, meter) => AppListCard(
            leading: const AppListIcon(icon: Icons.ac_unit_outlined),
            title: '${meter.meterCode} — Room ${meter.roomNumber}',
            subtitle: '${meter.unitsConsumed.toStringAsFixed(1)} units · ${meter.readingDate}',
            onTap: () => _openForm(context, ref, existing: meter),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹${meter.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    StatusChip(label: meter.status, color: statusColor(meter.status)),
                  ],
                ),
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'pay') _change(context, (meters) => meters.pay(meter.id));
                    if (action == 'delete') _delete(context, meter);
                  },
                  itemBuilder: (context) => [
                    if (meter.status != 'paid') const PopupMenuItem(value: 'pay', child: Text('Mark as Paid')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
