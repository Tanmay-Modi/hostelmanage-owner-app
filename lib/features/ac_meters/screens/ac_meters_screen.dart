import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/ac_meter.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'ac_meter_form_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class AcMetersScreen extends ConsumerWidget {
  const AcMetersScreen({super.key});

  Future<void> _openForm(BuildContext context, WidgetRef ref, {AcMeter? existing}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AcMeterFormScreen(existing: existing)),
    );
    if (saved == true) ref.invalidate(acMetersProvider);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, AcMeter meter) async {
    final confirmed = await confirmDelete(context, title: 'Delete this meter reading?');
    if (!confirmed) return;
    await ref.read(acMeterRepositoryProvider).delete(meter.id);
    ref.invalidate(acMetersProvider);
  }

  Future<void> _pay(WidgetRef ref, AcMeter meter) async {
    await ref.read(acMeterRepositoryProvider).pay(meter.id);
    ref.invalidate(acMetersProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metersAsync = ref.watch(acMetersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AC Meters')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(acMetersProvider.future),
        child: AsyncListView<AcMeter>(
          asyncValue: metersAsync,
          emptyIcon: LucideIcons.wind,
          emptyMessage: 'No AC meter readings yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, meter) => AppListCard(
            leading: const AppListIcon(icon: LucideIcons.wind),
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
                    StatusChip(label: meter.status, color: statusColor(context, meter.status)),
                  ],
                ),
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'pay') _pay(ref, meter);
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
