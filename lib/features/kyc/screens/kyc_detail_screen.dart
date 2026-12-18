import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/kyc_document.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/kyc_ui.dart';

final _kycDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(kycRepositoryProvider).get(id);
});

const _rejectReasons = [
  'Image is blurry — please re-upload',
  'Name doesn’t match records',
  'Document expired',
  'Wrong document type',
];

/// `SCREENS.kycDoc`. With [slot] it shows one document and its review
/// actions; without it, every document of the tenant.
class KycDetailScreen extends ConsumerStatefulWidget {
  const KycDetailScreen({super.key, required this.documentId, this.slot});

  final String documentId;
  final String? slot;

  @override
  ConsumerState<KycDetailScreen> createState() => _KycDetailScreenState();
}

class _KycDetailScreenState extends ConsumerState<KycDetailScreen> {
  bool _busy = false;

  Future<void> _review(String slotKey, String currentDocNumber, String status, {String? notes}) async {
    final providers = context.providers;
    setState(() => _busy = true);
    try {
      await ref.read(kycRepositoryProvider).reviewSlot(
            widget.documentId,
            slotKey,
            status: status,
            documentNumber: currentDocNumber,
            notes: notes,
          );
      providers.invalidate(_kycDetailProvider(widget.documentId));
      providers.invalidate(kycDocumentsProvider);
      if (!mounted) return;
      showToast(context, status == 'verified' ? '${slotLabel(slotKey)} verified' : 'Document rejected', kind: status == 'verified' ? ToastKind.success : ToastKind.info);
      if (widget.slot != null && status == 'verified') Navigator.of(context).maybePop();
    } on ApiException catch (e) {
      if (!mounted) return;
      showToast(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject(String slotKey, KycSlot s) async {
    final reason = await showHmSheet<String>(context, title: 'Reject document', builder: (ctx) => const _RejectSheet());
    if (reason == null || !mounted) return;
    await _review(slotKey, s.documentNumber ?? '', 'rejected', notes: reason);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_kycDetailProvider(widget.documentId));
    final doc = async.valueOrNull;
    final slot = widget.slot;
    return HmScreen(
      title: slot != null ? slotLabel(slot) : (doc?.tenantName ?? 'KYC'),
      large: false,
      hideTabBar: true,
      backLabel: 'KYC',
      onRefresh: () async {
        ref.invalidate(_kycDetailProvider(widget.documentId));
        await ref.read(_kycDetailProvider(widget.documentId).future);
      },
      children: [
        if (doc == null && async.hasError)
          ErrorCard(what: 'this document', onRetry: () => ref.invalidate(_kycDetailProvider(widget.documentId)))
        else if (doc == null)
          const SkeletonList(rows: 4, header: false)
        else
          ..._content(context, doc),
      ],
    );
  }

  List<Widget> _content(BuildContext context, KycDocument doc) {
    final c = context.c;
    final slot = widget.slot;
    final header = Row(children: [
      HmAvatar(name: doc.tenantName, size: 34),
      const SizedBox(width: 12),
      Expanded(child: Text(doc.tenantName, style: hmText(15, w: 700, color: c.text))),
      StatusBadge(docVerified(doc) ? 'verified' : doc.overallStatus),
    ]);

    if (slot == null) {
      final entries = doc.slots.entries.toList();
      return [
        header,
        const SizedBox(height: 16),
        if (entries.isEmpty)
          const EmptyCard(kind: 'upload', title: 'Nothing uploaded yet', message: 'Documents the tenant uploads from their app appear here for you to verify.')
        else
          HmList(children: [
            for (final e in entries)
              HmListItem(
                leading: HmTile(
                  icon: e.value.isSubmitted ? 'file' : 'upload',
                  tone: switch (slotState(e.value)) { 'verified' => Tone.green, 'pending' => Tone.amber, _ => Tone.red },
                ),
                title: slotLabel(e.key),
                subtitle: !e.value.isSubmitted
                    ? 'Not uploaded yet'
                    : slotState(e.value) == 'rejected' && (e.value.notes ?? '').isNotEmpty
                        ? e.value.notes!
                        : 'No. ${e.value.documentNumber}',
                trailing: StatusBadge(slotState(e.value)),
                onTap: e.value.isSubmitted ? () => hmPush(context, KycDetailScreen(documentId: doc.id, slot: e.key)) : null,
              ),
          ]),
      ];
    }

    final s = doc.slots[slot] ?? const KycSlot();
    final st = slotState(s);
    return [
      header,
      const SizedBox(height: 16),
      if (!s.isSubmitted)
        DashedBorder(
          color: c.border,
          child: AspectRatio(
            aspectRatio: 1.58,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              HmIcon('upload', size: 30, color: c.text2),
              const SizedBox(height: 8),
              Text('Not uploaded', style: hmText(15, w: 600, color: c.text)),
              Text('Ask ${doc.tenantName.split(' ').first} to upload it from the tenant app.', textAlign: TextAlign.center, style: T.small(context, color: c.text2)),
            ]),
          ),
        )
      else
        // The API returns document details, not the scanned image.
        AspectRatio(
          aspectRatio: 1.58,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: CssLinearGradient(160, const [Color(0xFFFFF8F2), Color(0xFFF5E8DC)]),
              boxShadow: c.sh1,
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(slotLabel(slot).toUpperCase(), style: hmText(13, w: 800, ls: .04, color: const Color(0xFF3B2A1E))),
              const SizedBox(height: 12),
              Row(children: [
                Container(
                  width: 62,
                  height: 76,
                  decoration: BoxDecoration(color: const Color(0xFFE9DCCF), borderRadius: BorderRadius.circular(8)),
                  child: const Center(child: HmIcon('user', size: 30, color: Color(0xFF8C7A6C))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(doc.tenantName, style: hmText(13, w: 700, color: const Color(0xFF3B2A1E), height: 1.6)),
                    Text('No. ${s.documentNumber}', style: hmText(13, color: const Color(0xFF3B2A1E), height: 1.6, tabular: true)),
                    if ((s.issuedBy ?? '').isNotEmpty) Text(s.issuedBy!, style: hmText(13, color: const Color(0xFF3B2A1E), height: 1.6)),
                  ]),
                ),
              ]),
            ]),
          ),
        ),
      if (st == 'rejected' && (s.notes ?? '').isNotEmpty) ...[
        const SizedBox(height: 16),
        HmCard(
          border: Border.all(color: c.dangerFill, width: 1.5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            HmIcon('alert', size: 18, color: c.danger),
            const SizedBox(width: 8),
            Expanded(child: Text(s.notes!, style: T.small(context))),
          ]),
        ),
      ],
      const SizedBox(height: 16),
      HmCard(
        child: KvList([
          ('Document', slotLabel(slot)),
          ('Status', StatusBadge(st)),
          ('Number', s.documentNumber ?? '—'),
          if ((s.issuedBy ?? '').isNotEmpty) ('Issued by', s.issuedBy),
          if (st != 'rejected' && (s.notes ?? '').isNotEmpty) ('Notes', s.notes),
        ]),
      ),
      if (st == 'pending' || st == 'rejected') ...[
        const SizedBox(height: 20),
        BtnRow(children: [
          if (st == 'pending') HmButton(label: 'Reject', kind: BtnKind.danger, block: true, disabled: _busy, onTap: () => _reject(slot, s)),
          HmButton(
            label: st == 'rejected' ? 'Verify anyway' : 'Approve',
            icon: 'check',
            iconSw: 2.4,
            kind: BtnKind.success,
            block: true,
            loading: _busy,
            onTap: () => _review(slot, s.documentNumber ?? '', 'verified'),
          ),
        ]),
      ],
    ];
  }
}

class _RejectSheet extends StatefulWidget {
  const _RejectSheet();
  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  int _i = 0;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      HmList(inSheet: true, inset: 14, children: [
        for (var j = 0; j < _rejectReasons.length; j++)
          HmCheckRow(radio: true, checked: _i == j, onTap: () => setState(() => _i = j), child: Text(_rejectReasons[j], style: hmText(15, color: c.text))),
      ]),
      const SizedBox(height: 20),
      HmButton(label: 'Reject document', kind: BtnKind.dangerSolid, block: true, onTap: () => Navigator.of(context).pop(_rejectReasons[_i])),
    ]);
  }
}
