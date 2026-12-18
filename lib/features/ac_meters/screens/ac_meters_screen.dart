import 'package:flutter/material.dart';
import '../../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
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

  Future<void> _delete(BuildContext context, WidgetRef ref, AcMeter meter) async {
    final providers = context.providers;
    final confirmed = await confirmDelete(context, title: 'Delete this meter reading?');
    if (!confirmed) return;
    await ref.read(acMeterRepositoryProvider).delete(meter.id);
    providers.invalidate(acMetersProvider);
  }

  Future<void> _pay(BuildContext context, WidgetRef ref, AcMeter meter) async {
    final providers = context.providers;
    await ref.read(acMeterRepositoryProvider).pay(meter.id);
    providers.invalidate(acMetersProvider);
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
                    if (action == 'pay') _pay(context, ref, meter);
                    if (action == 'delete') _delete(context, ref, meter);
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
