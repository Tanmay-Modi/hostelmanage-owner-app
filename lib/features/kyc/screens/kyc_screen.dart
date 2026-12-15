import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/kyc_document.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'kyc_detail_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class KycScreen extends ConsumerWidget {
  const KycScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kycAsync = ref.watch(kycDocumentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('KYC Documents')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(kycDocumentsProvider.future),
        child: AsyncListView<KycDocument>(
          asyncValue: kycAsync,
          emptyIcon: LucideIcons.badge_check,
          emptyMessage: 'No KYC documents yet.',
          separator: false,
          itemBuilder: (context, doc) => AppListCard(
            leading: const AppListIcon(icon: LucideIcons.badge_check),
            title: doc.tenantName,
            trailing: StatusChip(label: doc.overallStatus, color: statusColor(context, doc.overallStatus)),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => KycDetailScreen(documentId: doc.id)))
                .then((_) => ref.invalidate(kycDocumentsProvider)),
          ),
        ),
      ),
    );
  }
}
