import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/gate_pass.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../staff/screens/qr_scanner_screen.dart';
import 'gate_pass_detail_screen.dart';

class GatePassesScreen extends ConsumerWidget {
  const GatePassesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gatePassesAsync = ref.watch(gatePassesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gate Pass'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Scan Gate Pass',
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => QrScannerScreen(source: ref.read(ownerGatePassScanRepositoryProvider))))
                .then((_) => ref.invalidate(gatePassesProvider)),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(gatePassesProvider.future),
        child: AsyncListView<GatePass>(
          asyncValue: gatePassesAsync,
          emptyIcon: Icons.qr_code_outlined,
          emptyMessage: 'No gate pass requests yet.',
          separator: false,
          itemBuilder: (context, gatePass) => AppListCard(
            leading: const AppListIcon(icon: Icons.qr_code_outlined),
            title: '${gatePass.tenantName} · ${gatePass.typeLabel}',
            subtitle: 'Room ${gatePass.roomNumber} · ${gatePass.exitDate} ${gatePass.exitTime}',
            trailing: StatusChip(label: gatePass.statusLabel, color: statusColor(gatePass.status)),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => GatePassDetailScreen(gatePassId: gatePass.id)))
                .then((_) => ref.invalidate(gatePassesProvider)),
          ),
        ),
      ),
    );
  }
}
