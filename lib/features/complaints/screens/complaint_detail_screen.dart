import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/complaint.dart';
import '../../../shared/ui/ui.dart';
import '../widgets/complaint_ui.dart';
import '../../../core/l10n/l10n.dart';

final _complaintDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(complaintRepositoryProvider).get(id);
});

/// Prototype `SCREENS.complaintDetail`.
class ComplaintDetailScreen extends ConsumerStatefulWidget {
  const ComplaintDetailScreen({super.key, required this.complaintId});

  final String complaintId;

  @override
  ConsumerState<ComplaintDetailScreen> createState() => _ComplaintDetailScreenState();
}

class _ComplaintDetailScreenState extends ConsumerState<ComplaintDetailScreen> {
  final _replyController = TextEditingController();
  bool _busy = false;
  bool _sending = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _refresh() {
    ref.invalidate(_complaintDetailProvider(widget.complaintId));
    ref.invalidate(complaintsProvider);
  }

  Future<void> _sendReply() async {
    final message = _replyController.text.trim();
    if (message.isEmpty) return;
    setState(() => _sending = true);
    final ok = await runGuarded(context, () => ref.read(complaintRepositoryProvider).reply(widget.complaintId, message), success: tr('Update posted'));
    if (ok) {
      _replyController.clear();
      _refresh();
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _updateStatus(String status, String toast, {String? resolution, ToastKind kind = ToastKind.success}) async {
    setState(() => _busy = true);
    final ok = await runGuarded(context, () => ref.read(complaintRepositoryProvider).updateStatus(widget.complaintId, status, resolution: resolution, notifyWhatsapp: true));
    if (ok) {
      _refresh();
      if (mounted) showToast(context, toast, kind: kind);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _resolve() async {
    final resolution = await showHmSheet<String>(context, title: tr('Resolve complaint'), builder: (_) => const _ResolveSheet());
    if (resolution == null || resolution.isEmpty) return;
    await _updateStatus('resolved', tr('Complaint resolved · tenant notified'), resolution: resolution);
  }

  Future<void> _close() async {
    final ok = await confirmDialog(context, title: tr('Close complaint?'), message: tr('The complaint will be closed without a resolution note.'), ok: tr('Close'), icon: 'xCircle');
    if (ok) await _updateStatus('closed', tr('Complaint closed'), kind: ToastKind.info);
  }

  Future<void> _reopen() async {
    final ok = await confirmDialog(context, title: tr('Open complaint again?'), message: tr('Use this when the problem is back or was not fixed.'), ok: tr('Open again'), icon: 'wrench');
    if (ok) await _updateStatus('open', tr('Complaint opened again'), kind: ToastKind.info);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_complaintDetailProvider(widget.complaintId));
    final cmp = async.valueOrNull;
    return HmScreen(
      title: cmp?.subject ?? tr('Complaint'),
      large: false,
      backLabel: tr('Complaints'),
      onRefresh: () => ref.refresh(_complaintDetailProvider(widget.complaintId).future),
      children: [
        if (cmp != null)
          ..._body(context, cmp)
        else if (async.hasError)
          ErrorCard(what: 'complaint', onRetry: () => ref.invalidate(_complaintDetailProvider(widget.complaintId)))
        else
          const SkeletonList(rows: 3, header: false),
      ],
    );
  }

  List<Widget> _body(BuildContext context, Complaint cmp) {
    final c = context.c;
    final resolved = cmp.status == 'resolved' || cmp.status == 'closed';
    final ci = switch (cmp.status) { 'open' => 0, 'in_progress' => 1, _ => 2 };
    final created = parseDate(cmp.createdAt);
    final resolvedAt = parseDate(cmp.resolvedAt);
    return [
      Wrap(spacing: 6, runSpacing: 6, children: [
        StatusBadge(cmp.status, label: cmp.statusLabel.isEmpty ? null : tr(cmp.statusLabel)),
        if (cmp.category.isNotEmpty) HmBadge(cmp.category, tone: Tone.slate, icon: complaintIcon(cmp.category)),
      ]),
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
        child: Text(cmp.subject, style: T.largeTitle(context, size: 26)),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Text((cmp.description ?? '').isEmpty ? tr('No description added.') : cmp.description!, style: T.muted(context)),
      ),
      const SizedBox(height: 16),
      HmCard(child: StatusSteps(steps: [tr('Reported'), tr('In progress'), tr('Resolved')], current: ci, allDone: resolved)),
      const SizedBox(height: 12),
      HmCard(
        child: KvList([
          (tr('Raised by'), cmp.tenantName),
          if (created != null) (tr('Reported'), dtfmt(created)),
          if (resolvedAt != null) (tr('Resolved'), dtfmt(resolvedAt)),
          if ((cmp.resolution ?? '').isNotEmpty) (tr('Resolution'), Text(cmp.resolution!, textAlign: TextAlign.right, style: hmText(14.5, w: 500, color: c.text))),
        ]),
      ),
      const SizedBox(height: 12),
      if (cmp.status == 'open')
        BtnRow(children: [
          HmButton(label: tr('Close'), icon: 'x', kind: BtnKind.ghost, size: BtnSize.md, disabled: _busy, onTap: _close),
          HmButton(label: tr('Start work'), icon: 'wrench', kind: BtnKind.primary, size: BtnSize.md, loading: _busy, onTap: () => _updateStatus('in_progress', tr('Marked in progress'))),
        ])
      else if (cmp.status == 'in_progress')
        BtnRow(children: [
          HmButton(label: tr('Close'), icon: 'x', kind: BtnKind.ghost, size: BtnSize.md, disabled: _busy, onTap: _close),
          HmButton(label: tr('Mark resolved'), icon: 'check', iconSw: 2.4, kind: BtnKind.success, size: BtnSize.md, loading: _busy, onTap: _resolve),
        ])
      else if (resolved)
        HmButton(label: tr('Open again'), kind: BtnKind.ghost, size: BtnSize.md, block: true, loading: _busy, onTap: _reopen),
      SectionHeader(tr('Activity')),
      HmCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (cmp.replies.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(tr('No updates yet.'), style: T.small(context, color: c.text2)))
          else
            Timeline(items: [
              for (final r in cmp.replies.reversed)
                TimelineItem(
                  icon: r.fromOwner ? 'chat' : 'msg',
                  tone: r.fromOwner ? Tone.indigo : Tone.slate,
                  title: Text(r.message, style: T.small(context, w: 600)),
                  sub: Text([r.author, if (parseDate(r.createdAt) != null) dtfmt(parseDate(r.createdAt)!)].join(' · '), style: T.xs(context, color: c.text2)),
                ),
            ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: HmField(label: tr('Add an update'), hint: tr('e.g. Part ordered, fixing tomorrow'), controller: _replyController, inSheet: true)),
            const SizedBox(width: 8),
            HmIconButton(
              icon: 'send',
              iconSize: 19,
              size: 52,
              radius: 14,
              bg: c.primaryBtn,
              color: Colors.white,
              filled: true,
              semanticLabel: tr('Post update'),
              onTap: _sending ? null : _sendReply,
              child: _sending ? const HmSpinner(size: 18) : null,
            ),
          ]),
        ]),
      ),
    ];
  }
}

class _ResolveSheet extends StatefulWidget {
  const _ResolveSheet();
  @override
  State<_ResolveSheet> createState() => _ResolveSheetState();
}

class _ResolveSheetState extends State<_ResolveSheet> {
  final _t = TextEditingController();
  bool _err = false;
  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      HmField(label: tr('Resolution notes'), hint: tr('What was done to fix it?'), controller: _t, inSheet: true, maxLines: 3, minLines: 2, error: _err, onChanged: (_) => setState(() => _err = false)),
      if (_err) FieldError(tr('Add a short resolution note')),
      const SizedBox(height: 20),
      HmButton(
        label: tr('Mark resolved'),
        kind: BtnKind.success,
        block: true,
        onTap: () {
          final v = _t.text.trim();
          if (v.isEmpty) return setState(() => _err = true);
          Navigator.of(context).pop(v);
        },
      ),
    ]);
  }
}
