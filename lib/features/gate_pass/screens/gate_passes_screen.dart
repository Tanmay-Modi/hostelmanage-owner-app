import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/status_chip.dart';
import 'gate_pass_detail_screen.dart';

class GatePassesScreen extends ConsumerWidget {
  const GatePassesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gatePassesAsync = ref.watch(gatePassesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Gate Pass')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(gatePassesProvider.future),
        child: gatePassesAsync.when(
          data: (gatePasses) {
            if (gatePasses.isEmpty) {
              return ListView(
                children: const [
                  Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No gate pass requests yet.'))),
                ],
              );
            }
            return ListView.separated(
              itemCount: gatePasses.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final gatePass = gatePasses[index];
                return ListTile(
                  title: Text('${gatePass.tenantName} · ${gatePass.typeLabel}'),
                  subtitle: Text('Room ${gatePass.roomNumber} · ${gatePass.exitDate} ${gatePass.exitTime}'),
                  trailing: StatusChip(label: gatePass.statusLabel, color: statusColor(gatePass.status)),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => GatePassDetailScreen(gatePassId: gatePass.id)))
                      .then((_) => ref.invalidate(gatePassesProvider)),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Could not load gate passes: $error')),
        ),
      ),
    );
  }
}
