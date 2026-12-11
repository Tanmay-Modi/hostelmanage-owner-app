import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/bed.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'bed_detail_screen.dart';

class BedsScreen extends ConsumerWidget {
  const BedsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bedsAsync = ref.watch(bedsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Beds')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(bedsProvider.future),
        child: AsyncListView<Bed>(
          asyncValue: bedsAsync,
          emptyIcon: Icons.bed_outlined,
          emptyMessage: 'No beds found for your property.',
          itemBuilder: (context, bed) => ListTile(
            title: Text('Room ${bed.roomNumber} — Bed ${bed.bedCode}'),
            subtitle: Text('₹${bed.monthlyRent.toStringAsFixed(0)}/mo'),
            trailing: StatusChip(label: bed.status ?? '', color: statusColor(bed.status ?? '')),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => BedDetailScreen(bedId: bed.id)))
                .then((_) => ref.invalidate(bedsProvider)),
          ),
        ),
      ),
    );
  }
}
