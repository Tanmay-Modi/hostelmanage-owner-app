import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/status_chip.dart';
import 'kyc_detail_screen.dart';

class KycScreen extends ConsumerWidget {
  const KycScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kycAsync = ref.watch(kycDocumentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('KYC Documents')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(kycDocumentsProvider.future),
        child: kycAsync.when(
          data: (documents) {
            if (documents.isEmpty) {
              return ListView(
                children: const [
                  Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No KYC documents yet.'))),
                ],
              );
            }
            return ListView.separated(
              itemCount: documents.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final doc = documents[index];
                return ListTile(
                  title: Text(doc.tenantName),
                  trailing: StatusChip(label: doc.overallStatus, color: statusColor(doc.overallStatus)),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => KycDetailScreen(documentId: doc.id)))
                      .then((_) => ref.invalidate(kycDocumentsProvider)),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Could not load KYC documents: $error')),
        ),
      ),
    );
  }
}
