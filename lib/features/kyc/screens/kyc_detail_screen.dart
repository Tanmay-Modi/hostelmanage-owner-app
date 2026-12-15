import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_toast.dart';

const _slotLabels = {
  'aadhaar_front': 'Aadhaar (Front)',
  'aadhaar_back': 'Aadhaar (Back)',
  'pan': 'PAN Card',
  'passport': 'Passport',
  'voter_id': 'Voter ID',
  'driving_license': 'Driving License',
  'college_id': 'College ID',
  'company_id': 'Company ID',
  'selfie': 'Selfie with Aadhaar',
};

final _kycDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(kycRepositoryProvider).get(id);
});

class KycDetailScreen extends ConsumerStatefulWidget {
  const KycDetailScreen({super.key, required this.documentId});

  final String documentId;

  @override
  ConsumerState<KycDetailScreen> createState() => _KycDetailScreenState();
}

class _KycDetailScreenState extends ConsumerState<KycDetailScreen> {
  bool _busy = false;

  Future<void> _review(String slotKey, String currentDocNumber, String status) async {
    if (status == 'rejected') {
      final confirmed = await confirmDelete(
        context,
        title: 'Reject this document?',
        message: 'The tenant will need to resubmit ${_slotLabels[slotKey] ?? slotKey}.',
        confirmLabel: 'Reject',
      );
      if (!confirmed) return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(kycRepositoryProvider).reviewSlot(
            widget.documentId,
            slotKey,
            status: status,
            documentNumber: currentDocNumber,
          );
      ref.invalidate(_kycDetailProvider(widget.documentId));
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final docAsync = ref.watch(_kycDetailProvider(widget.documentId));

    return Scaffold(
      appBar: AppBar(title: const Text('KYC Document')),
      body: docAsync.when(
        data: (doc) {
          final submittedSlots = doc.slots.entries.where((e) => e.value.isSubmitted).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(doc.tenantName, style: Theme.of(context).textTheme.titleLarge),
                  StatusChip(label: doc.overallStatus, color: statusColor(context, doc.overallStatus)),
                ],
              ),
              const SizedBox(height: 16),
              if (submittedSlots.isEmpty) const Text('No documents submitted yet.'),
              if (_busy) const Center(child: CircularProgressIndicator()),
              ...submittedSlots.map((entry) {
                final slot = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_slotLabels[entry.key] ?? entry.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                            StatusChip(label: slot.status ?? 'pending', color: statusColor(context, slot.status ?? 'pending')),
                          ],
                        ),
                        Text('No. ${slot.documentNumber}'),
                        if (slot.status != 'verified' && slot.status != 'rejected' && !_busy) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _review(entry.key, slot.documentNumber ?? '', 'verified'),
                                  child: const Text('Verify'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _review(entry.key, slot.documentNumber ?? '', 'rejected'),
                                  child: const Text('Reject'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load document.'))),
      ),
    );
  }
}
