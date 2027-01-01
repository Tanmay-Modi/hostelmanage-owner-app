import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../shared/ui/ui.dart';
import '../../../core/l10n/l10n.dart';

class BroadcastScreen extends ConsumerStatefulWidget {
  const BroadcastScreen({super.key});

  @override
  ConsumerState<BroadcastScreen> createState() => _BroadcastScreenState();
}

class _BroadcastScreenState extends ConsumerState<BroadcastScreen> {
  final _msg = TextEditingController();
  bool _sending = false;
  bool _reminding = false;
  List<Map<String, dynamic>>? _history;
  bool _loadingHistory = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() => _loadingHistory = true);
    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null) return;
      final data = await ref.read(broadcastRepositoryProvider).history(propertyId);
      if (mounted) setState(() {
        _history = data;
        _loadingHistory = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  Future<void> _sendBroadcast() async {
    final message = _msg.text.trim();
    if (message.isEmpty) {
      showToast(context, tr('Type a message to send'), kind: ToastKind.error);
      return;
    }
    setState(() => _sending = true);
    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null) return;
      final result = await ref.read(broadcastRepositoryProvider).send(propertyId: propertyId, message: message);
      final sent = result['sent_count'] ?? 0;
      if (!mounted) return;
      _msg.clear();
      showToast(context, tr('WhatsApp sent to {0} tenants', [sent]));
      _loadHistory();
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sendReminder() async {
    final ok = await confirmDialog(context, title: tr('Send rent reminders?'), message: tr('All tenants with pending or overdue rent will get a WhatsApp reminder.'), ok: tr('Send reminders'), icon: 'chat');
    if (!ok) return;
    setState(() => _reminding = true);
    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null) return;
      final result = await ref.read(paymentRepositoryProvider).remind(propertyId);
      final sent = result['sent_count'] ?? 0;
      if (!mounted) return;
      showToast(context, tr('Reminder sent to {0} tenants', [sent]));
      _loadHistory();
    } on ApiException catch (e) {
      if (mounted) showToast(context, e.displayMessage, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _reminding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return HmScreen(
      title: tr('WhatsApp broadcast'),
      hideTabBar: true,
      onRefresh: _loadHistory,
      children: [
        HeroCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              HmTile(icon: 'chat', tone: Tone.green, size: 40, bg: c.card),
              const SizedBox(width: 10),
              Expanded(child: Text(tr('Send to all tenants'), style: hmText(16, w: 700, color: c.text))),
            ]),
            const SizedBox(height: 14),
            HmField(
              label: tr('Message'),
              hint: tr('e.g. Water supply will be off tomorrow 10 AM – 2 PM'),
              controller: _msg,
              maxLines: 4,
              minLines: 3,
              maxLength: 600,
            ),
            const SizedBox(height: 12),
            HmButton(
              label: tr('Send via WhatsApp'),
              icon: 'chat',
              block: true,
              loading: _sending,
              loadingLabel: tr('Sending…'),
              onTap: _sending ? null : _sendBroadcast,
            ),
          ]),
        ),
        const SizedBox(height: 12),
        HmButton(
          label: tr('Send rent reminders'),
          icon: 'rupee',
          kind: BtnKind.ghost,
          block: true,
          loading: _reminding,
          loadingLabel: tr('Sending…'),
          onTap: _reminding ? null : _sendReminder,
        ),
        SectionHeader(tr('Broadcast history')),
        if (_loadingHistory)
          const SkeletonList(rows: 3, header: false)
        else if (_history == null || _history!.isEmpty)
          EmptyCard(kind: 'chat', title: tr('No broadcasts yet'), message: tr('Messages you send to tenants will appear here.'))
        else
          HmList(children: [
            for (final h in _history!) _HistoryRow(h),
          ]),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow(this.h);
  final Map<String, dynamic> h;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final type = h['activity_type'] as String? ?? '';
    final label = h['activity_label'] as String? ?? type;
    final sent = h['sent_count'] as int? ?? 0;
    final failed = h['failed_count'] as int? ?? 0;
    final created = parseDate(h['created_at'] as String?);
    final preview = h['preview'] as String? ?? '';
    final (icon, tone) = switch (type) {
      'notice' => ('megaphone', Tone.amber),
      'payment_reminder' => ('rupee', Tone.green),
      'payment_receipt' => ('receipt', Tone.green),
      'complaint' => ('wrench', Tone.blue),
      'gate_pass' => ('qr', Tone.violet),
      'broadcast' => ('chat', Tone.green),
      _ => ('chat', Tone.slate),
    };
    return HmListItem(
      leading: HmTile(icon: icon, tone: tone),
      titleWidget: Text(label, style: hmText(15, w: 600, color: c.text), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: [
        if (preview.isNotEmpty) preview,
        tr('{0} sent{1}', [sent, failed > 0 ? tr(', {0} failed', [failed]) : '']),
        if (created != null) ago(created),
      ].join(' · '),
    );
  }
}
