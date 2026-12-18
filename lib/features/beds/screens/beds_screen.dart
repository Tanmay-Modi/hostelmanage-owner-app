import 'package:flutter/material.dart';
import '../../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/bed.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'bed_bulk_create_form_screen.dart';
import 'bed_create_form_screen.dart';
import 'bed_detail_screen.dart';

class BedsScreen extends ConsumerWidget {
  const BedsScreen({super.key});

  Future<void> _showAddMenu(BuildContext context, WidgetRef ref) async {
    final providers = context.providers;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const HmIcon('bed'),
              title: const Text('Add a single bed'),
              onTap: () => Navigator.pop(ctx, 'single'),
            ),
            ListTile(
              leading: const HmIcon('layers'),
              title: const Text('Add multiple beds (bulk)'),
              onTap: () => Navigator.pop(ctx, 'bulk'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted) return;
    bool? created;
    if (action == 'single') {
      created = await Navigator.of(context).push<bool>(HmPageRoute(hideTabBar: true, builder: (_) => const BedCreateFormScreen()));
    } else if (action == 'bulk') {
      created = await Navigator.of(context).push<bool>(HmPageRoute(hideTabBar: true, builder: (_) => const BedBulkCreateFormScreen()));
    }
    if (created == true) providers.invalidate(bedsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bedsAsync = ref.watch(bedsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Beds')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMenu(context, ref),
        child: const HmIcon('plus'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(bedsProvider.future),
        child: AsyncListView<Bed>(
          asyncValue: bedsAsync,
          emptyIcon: Icons.bed_outlined,
          emptyMessage: 'No beds found for your property. Tap + to add one.',
          separator: false,
          itemBuilder: (context, bed) => AppListCard(
            leading: const AppListIcon(icon: Icons.bed_outlined),
            title: 'Room ${bed.roomNumber} — Bed ${bed.bedCode}',
            subtitle: '₹${bed.monthlyRent.toStringAsFixed(0)}/mo',
            trailing: StatusChip(label: bed.status ?? '', color: statusColor(bed.status ?? '')),
            onTap: () => Navigator.of(context)
                .push(HmPageRoute(hideTabBar: true, builder: (_) => BedDetailScreen(bedId: bed.id)))
                .then((_) => ref.invalidate(bedsProvider)),
          ),
        ),
      ),
    );
  }
}
