import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/kyc_document.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/kyc_ui.dart';
import 'kyc_detail_screen.dart';
import '../../../core/l10n/l10n.dart';

/// `SCREENS.kyc`.
class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({super.key});

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  String _f = 'pending';

  Future<void> _open(KycDocument d, String slot) async {
    final providers = context.providers;
    await hmPush(context, KycDetailScreen(documentId: d.id, slot: slot));
    providers.invalidate(kycDocumentsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final async = ref.watch(kycDocumentsProvider);
    final docs = async.valueOrNull ?? const <KycDocument>[];
    final rows = [for (final d in docs) for (final e in d.slots.entries) (d, e.key, e.value)];
    final pend = rows.where((r) => slotState(r.$3) == 'pending').toList();
    final miss = rows.where((r) => !docVerified(r.$1) && slotState(r.$3) == 'rejected').toList();
    final empty = docs.where((d) => d.slots.values.every((s) => !s.isSubmitted)).toList();
    final ver = docs.where(docVerified).toList();
    final total = docs.isEmpty ? 1 : docs.length;

    Widget docRow((KycDocument, String, KycSlot) r) => HmListItem(
          leading: HmAvatar(name: r.$1.tenantName, size: 34),
          title: r.$1.tenantName,
          subtitle: '${slotLabel(r.$2)}${r.$3.documentNumber != null ? tr(' · No. {0}', [r.$3.documentNumber]) : ''}',
          trailing: StatusBadge(slotState(r.$3)),
          onTap: () => _open(r.$1, r.$2),
        );

    Widget body;
    if (async.isLoading && !async.hasValue) {
      body = const SkeletonList(rows: 5, header: false);
    } else if (async.hasError && !async.hasValue) {
      body = ErrorCard(what: 'KYC documents', onRetry: () => ref.invalidate(kycDocumentsProvider));
    } else if (_f == 'pending') {
      body = pend.isEmpty
          ? EmptyCard(kind: 'ok', title: tr('All documents reviewed'), message: tr('New uploads from tenants will appear here for verification.'))
          : HmList(children: [for (final r in pend) docRow(r)]);
    } else if (_f == 'missing') {
      body = miss.isEmpty && empty.isEmpty
          ? EmptyCard(kind: 'ok', title: tr('Nothing missing'), message: tr('Every tenant has uploaded their documents.'))
          : HmList(children: [
              for (final r in miss) docRow(r),
              for (final d in empty)
                HmListItem(
                  leading: HmAvatar(name: d.tenantName, size: 34),
                  title: d.tenantName,
                  subtitle: tr('No documents uploaded yet'),
                  trailing: const StatusBadge('missing'),
                  onTap: () async {
                    final providers = context.providers;
                    await hmPush(context, KycDetailScreen(documentId: d.id));
                    providers.invalidate(kycDocumentsProvider);
                  },
                ),
            ]);
    } else {
      body = ver.isEmpty
          ? EmptyCard(kind: 'idcard', title: tr('No verified tenants yet'), message: tr('Tenants appear here once one ID document is verified.'))
          : HmList(children: [
              for (final d in ver)
                HmListItem(
                  compact: true,
                  leading: HmAvatar(name: d.tenantName, size: 34),
                  title: d.tenantName,
                  subtitle: tr('{0} verified', [plural(d.slots.values.where((s) => slotState(s) == 'verified').length, 'document')]),
                  trailing: HmIcon('shield', size: 20, sw: 2, color: c.success),
                  onTap: () async {
                    final providers = context.providers;
                    await hmPush(context, KycDetailScreen(documentId: d.id));
                    providers.invalidate(kycDocumentsProvider);
                  },
                ),
            ]);
    }

    final toReview = docs.where((d) => !docVerified(d) && d.slots.values.any((s) => slotState(s) == 'pending')).length;
    final rest = (docs.length - ver.length - toReview).clamp(0, docs.length);
    return HmScreen(
      title: tr('KYC documents'),
      hideTabBar: true,
      subtitle: async.hasValue ? Text(tr('{0} of {1} tenants fully verified', [ver.length, docs.length])) : null,
      onRefresh: () async {
        ref.invalidate(kycDocumentsProvider);
        await ref.read(kycDocumentsProvider.future);
      },
      children: [
        if (async.hasValue && docs.isNotEmpty)
          HmCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(tr('Verification progress'), style: hmText(15, w: 600, color: c.text))),
                Text('${(ver.length / total * 100).round()}%', style: hmText(15, w: 700, color: c.text, tabular: true)),
              ]),
              const SizedBox(height: 12),
              StackBar(parts: [
                (ver.length / total, c.successFill),
                (toReview / total, c.warningFill),
                (rest / total, c.dangerFill),
              ]),
              ChartLegend(items: [
                (c.successFill, tr('Verified {0}', [ver.length]), false),
                (c.warningFill, tr('To review {0}', [toReview]), false),
                (c.dangerFill, tr('Missing / rejected {0}', [rest]), false),
              ]),
            ]),
          ),
        const SizedBox(height: 16),
        HmChips<String>(
          value: _f,
          onChanged: (v) => setState(() => _f = v),
          options: [('pending', tr('To review'), pend.length), ('missing', tr('Missing'), miss.length + empty.length), ('verified', tr('Verified'), ver.length)],
        ),
        const SizedBox(height: 12),
        body,
      ],
    );
  }
}
