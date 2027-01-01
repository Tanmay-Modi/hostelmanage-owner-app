import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/kyc_document.dart';
import '../../../data/models/payment.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/ui/ui.dart';
import '../../invoices/screens/create_invoice_screen.dart';
import '../../kyc/screens/kyc_detail_screen.dart';
import '../../payments/payment_math.dart';
import '../../payments/widgets/payment_flows.dart';
import '../../payments/widgets/payment_ui.dart';
import '../../rooms/screens/room_detail_screen.dart';
import 'add_edit_tenant_screen.dart';
import 'check_out_screen.dart';
import 'tenants_screen.dart';
import '../../../core/l10n/l10n.dart';

final _tenantDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(tenantRepositoryProvider).get(id);
});

Map<String, String> get kIdProofTypes => {
  'aadhaar': tr('Aadhaar Card'),
  'pan': tr('PAN Card'),
  'passport': tr('Passport'),
  'voter_id': tr('Voter ID'),
  'driving_license': tr('Driving License'),
  'college_id': tr('College ID'),
  'company_id': tr('Company ID'),
  'selfie': tr('Selfie with Aadhaar'),
};

Map<String, String> get _slotLabels => {
  'aadhaar_front': tr('Aadhaar (front)'),
  'aadhaar_back': tr('Aadhaar (back)'),
  'pan': tr('PAN card'),
  'passport': tr('Passport'),
  'voter_id': tr('Voter ID'),
  'driving_license': tr('Driving licence'),
  'college_id': tr('College ID'),
  'company_id': tr('Company ID'),
  'selfie': tr('Selfie with Aadhaar'),
};

/// `SCREENS.tenant` — tenant profile.
class TenantDetailScreen extends ConsumerStatefulWidget {
  const TenantDetailScreen({super.key, required this.tenantId});

  final String tenantId;

  @override
  ConsumerState<TenantDetailScreen> createState() => _TenantDetailScreenState();
}

class _TenantDetailScreenState extends ConsumerState<TenantDetailScreen> {
  String _tab = 'overview';

  Future<void> _edit(Tenant t) async {
    final providers = context.providers;
    final saved = await hmPush<bool>(context, AddEditTenantScreen(tenant: t), form: true);
    if (saved == true) {
      providers.invalidate(_tenantDetailProvider(widget.tenantId));
      if (mounted) showToast(context, tr('Tenant details saved'));
    }
  }

  Future<void> _payment(Tenant t) async {
    final providers = context.providers;
    await recordPaymentFlow(context, tenant: t);
    providers.invalidate(_tenantDetailProvider(widget.tenantId));
  }

  void _invoice(Tenant t) {
    final b = t.activeBooking!;
    hmPush(context, CreateInvoiceScreen(bookingId: b.id, tenantName: t.name, suggestedAmount: b.monthlyRent), form: true);
  }

  Future<void> _checkout(Tenant t) async {
    final providers = context.providers;
    final b = t.activeBooking!;
    if (await checkOutFlow(context, bookingId: b.id, tenantId: t.id, tenantName: t.name, roomNumber: b.roomNumber)) {
      providers.invalidate(_tenantDetailProvider(widget.tenantId));
    }
  }

  Future<void> _sendReminder(Tenant t) async {
    final ok = await confirmDialog(context, title: tr('Send payment reminder?'), message: tr('{0} will receive a WhatsApp payment reminder.', [t.name]), ok: tr('Send'), icon: 'chat');
    if (ok != true || !mounted) return;
    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null || !mounted) return;
      final result = await ref.read(paymentRepositoryProvider).remind(propertyId, tenantId: t.id);
      if (!mounted) return;
      final sent = (result['sent_count'] as num?)?.toInt() ?? 0;
      showToast(
        context,
        sent > 0 ? tr('Reminder sent to {0}', [t.name]) : tr('No reminder was sent: {0} has no unpaid bill, or no WhatsApp number', [t.name]),
        kind: sent > 0 ? ToastKind.success : ToastKind.warn,
      );
    } catch (e) {
      if (mounted) showToast(context, friendlyError(e), kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_tenantDetailProvider(widget.tenantId));
    final t = async.valueOrNull;
    return HmScreen(
      title: t?.name ?? tr('Tenant'),
      large: false,
      hideTabBar: true,
      backLabel: tr('Tenants'),
      onRefresh: () async {
        ref.invalidate(_tenantDetailProvider(widget.tenantId));
        ref.invalidate(paymentsProvider);
        await ref.read(_tenantDetailProvider(widget.tenantId).future);
      },
      right: [
        if (t != null && tenantStay(t) != 'left') HmIconButton(icon: 'edit', onTap: () => _edit(t), semanticLabel: tr('Edit tenant')),
      ],
      children: [
        if (t == null && async.hasError)
          ErrorCard(what: 'this tenant', onRetry: () => ref.invalidate(_tenantDetailProvider(widget.tenantId)))
        else if (t == null)
          const _HeaderSkeleton()
        else
          ..._body(context, t),
        if (t != null && t.activeBooking != null && tenantIsActive(t))
          OutlinedButton(
            onPressed: () => _checkout(t),
            child: Text(tr('Check out tenant')),
          ),
      ],
    );
  }

  List<Widget> _body(BuildContext context, Tenant t) {
    final c = context.c;
    final payments = ref.watch(tenantPaymentsProvider(t.id)).valueOrNull ?? const <Payment>[];
    final rent = tenantRent(t.id, t.name, t.activeBooking?.roomNumber, payments);
    final active = tenantIsActive(t);
    final st = active ? rent.state : tenantStay(t);
    final kycOk = !tenantKycPending(t);
    final b = t.activeBooking;

    Widget actBtn(String icon, String label, VoidCallback onTap) => Expanded(
          child: Pressable(
            onTap: onTap,
            child: Column(children: [
              HmIconButton(icon: icon, size: 48, iconSize: 21, filled: true, color: c.primary, onTap: onTap, semanticLabel: label),
              const SizedBox(height: 4),
              Text(label, style: T.xs(context, color: c.text2, w: 600)),
            ]),
          ),
        );

    return [
      FadeInUp(
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(children: [
            HmAvatar(name: t.name, size: 84),
            const SizedBox(height: 12),
            Text(t.name, textAlign: TextAlign.center, style: T.largeTitle(context, size: 26)),
            const SizedBox(height: 2),
            Text(
              [if (b != null) tr('Room {0}', [b.roomNumber]) else tr('No active booking'), if ((t.phone ?? '').isNotEmpty) fmtPhone(t.phone!)].join(' · '),
              textAlign: TextAlign.center,
              style: T.small(context, color: c.text2),
            ),
            const SizedBox(height: 8),
            Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
              if (st != null) StatusBadge(st),
              kycOk ? HmBadge(tr('KYC verified'), tone: Tone.green, icon: 'shield') : HmBadge(tr('KYC incomplete'), tone: Tone.amber, icon: 'idcard'),
              if (!t.isActive) const StatusBadge('inactive'),
            ]),
          ]),
        ),
      ),
      if (active) ...[
        const SizedBox(height: 20),
        Row(children: [
          actBtn('rupee', tr('Payment'), () => _payment(t)),
          const SizedBox(width: 6),
          actBtn('receipt', tr('Invoice'), () => _invoice(t)),
          const SizedBox(width: 6),
          actBtn('chat', tr('Remind'), () => _sendReminder(t)),
          const SizedBox(width: 6),
          actBtn('edit', tr('Edit'), () => _edit(t)),
        ]),
      ],
      const SizedBox(height: 20),
      HmSegmented<String>(
        value: _tab,
        onChanged: (v) => setState(() => _tab = v),
        options: [('overview', tr('Overview')), ('payments', tr('Payments')), ('docs', tr('Documents'))],
      ),
      ...switch (_tab) {
        'payments' => _payments(context, t, rent),
        'docs' => _docs(context, t),
        _ => _overview(context, t, rent, st),
      },
    ];
  }

  List<Widget> _overview(BuildContext context, Tenant t, TenantRent rent, String? st) {
    final c = context.c;
    final b = t.activeBooking;
    final rooms = ref.watch(roomsProvider).valueOrNull;
    final room = b == null ? null : rooms?.where((r) => r.roomNumber == b.roomNumber).firstOrNull;
    final now = DateTime.now();
    Widget title(String s) => Text(s, style: hmText(15, w: 700, color: c.text));
    return [
      if (b != null) ...[
        const SizedBox(height: 12),
        HmCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [Expanded(child: title(tr('Rent'))), if (st != null) StatusBadge(st)]),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(st == 'paid' ? tr('{0} rent paid', [kFullMonths[now.month - 1]]) : tr('Outstanding'), style: T.label(context)),
                  const SizedBox(height: 4),
                  Text(inr(st == 'paid' ? rent.paidFor(thisMonth()) : rent.balance), style: T.moneyXl(context, color: st == 'overdue' ? c.danger : null)),
                ]),
              ),
              if (st != 'paid') HmButton(label: tr('Record'), icon: 'rupee', size: BtnSize.sm, onTap: () => _payment(t)),
            ]),
            const SizedBox(height: 12),
            KvList([
              (tr('Monthly rent'), inr(b.monthlyRent)),
              if (rent.nextDue != null) (tr('Next due'), dfmt(rent.nextDue!, year: true)),
              for (final p in rent.partPaid) (tr('Part paid'), tr('{0} of {1}', [inr(receivedAmount(p)), inr(p.amount)])),
              (tr('Rent paid'), inr(rent.totalPaid)),
              if (rent.inReview > 0) (tr('Sent, to be checked'), inr(rent.inReview)),
              if (rent.depositPaid > 0) (tr('Deposit paid'), inr(rent.depositPaid)),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        HmCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            title(tr('Stay')),
            const SizedBox(height: 8),
            KvList([
              (
                tr('Room'),
                room == null
                    ? tr('Room {0}', [b.roomNumber])
                    : GestureDetector(
                        onTap: () => hmPush(context, RoomDetailScreen(roomId: room.id)),
                        child: Text(tr('Room {0}', [b.roomNumber]), style: hmText(14.5, w: 600, color: c.primary)),
                      ),
              ),
              if (room != null) (tr('Room type'), '${tr(room.typeLabel)}${room.isAc ? tr(' · AC') : ''}'),
              (tr('Checked in'), dstr(b.checkIn, year: true)),
            ]),
          ]),
        ),
      ],
      const SizedBox(height: 12),
      HmCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          title(tr('Personal')),
          const SizedBox(height: 8),
          KvList([
            (tr('Mobile'), (t.phone ?? '').isEmpty ? '—' : fmtPhone(t.phone!)),
            (tr('Email'), t.email.isEmpty ? '—' : t.email),
            if ((t.dateOfBirth ?? '').isNotEmpty) (tr('Date of birth'), dstr(t.dateOfBirth, year: true)),
            if ((t.idProofType ?? '').isNotEmpty) (tr('ID proof'), kIdProofTypes[t.idProofType] ?? t.idProofType),
            if ((t.idProofNumber ?? '').isNotEmpty) (tr('ID number'), t.idProofNumber),
            if ((t.permanentAddress ?? '').isNotEmpty) (tr('Address'), t.permanentAddress),
            if (t.createdAt.isNotEmpty) (tr('Joined'), dstr(t.createdAt, year: true)),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      HmCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          title(tr('Emergency contact')),
          const SizedBox(height: 12),
          Row(children: [
            const HmTile(icon: 'user', tone: Tone.slate),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text((t.emergencyContactName ?? '').isEmpty ? tr('Not added') : t.emergencyContactName!, style: hmText(15, w: 600, color: c.text)),
                if ((t.emergencyContactPhone ?? '').isNotEmpty) Text(fmtPhone(t.emergencyContactPhone!), style: T.small(context, color: c.text2)),
              ]),
            ),
          ]),
        ]),
      ),
    ];
  }

  List<Widget> _payments(BuildContext context, Tenant t, TenantRent rent) {
    final c = context.c;
    final async = ref.watch(tenantPaymentsProvider(t.id));
    if (!async.hasValue) {
      return [const SizedBox(height: 12), if (async.hasError) ErrorCard(what: 'payments', onRetry: () => ref.invalidate(tenantPaymentsProvider(t.id))) else const SkeletonList(rows: 4, header: false)];
    }
    final pays = rent.payments;
    if (pays.isEmpty) {
      return [
        const SizedBox(height: 12),
        EmptyCard(
          kind: 'pay',
          title: tr('No payment history'),
          message: tr('Payments you record for this tenant will appear here.'),
          action: tenantIsActive(t) ? HmButton(label: tr('Record payment'), size: BtnSize.sm, onTap: () => _payment(t)) : null,
        ),
      ];
    }
    return [
      const SizedBox(height: 12),
      HmCard(
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('Rent paid'), style: T.label(context)),
              const SizedBox(height: 4),
              Text(inr(rent.totalPaid), style: T.moneyL(context)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(tr('Payments'), style: T.label(context)),
            const SizedBox(height: 4),
            Text('${pays.where(isReceived).length}', style: T.moneyL(context)),
          ]),
        ]),
      ),
      if (rent.balance > 0) ...[
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(tr('{0} outstanding across {1}', [inr(rent.balance), plural(rent.unpaid.length, 'record')]), style: T.xs(context, color: c.text2)),
        ),
      ],
      const SizedBox(height: 12),
      HmList(children: [for (final p in pays) PayRow(payment: p)]),
    ];
  }

  List<Widget> _docs(BuildContext context, Tenant t) {
    final async = ref.watch(kycDocumentsProvider);
    if (!async.hasValue) {
      return [const SizedBox(height: 12), if (async.hasError) ErrorCard(what: 'documents', onRetry: () => ref.invalidate(kycDocumentsProvider)) else const SkeletonList(rows: 3, header: false)];
    }
    final docs = async.value!.where((d) => d.tenantId != null ? d.tenantId == t.id : d.tenantName == t.name).toList();
    final rows = <(KycDocument, String, KycSlot)>[
      for (final d in docs)
        for (final e in d.slots.entries)
          if (e.value.isSubmitted) (d, e.key, e.value),
    ];
    if (rows.isEmpty) {
      return [
        const SizedBox(height: 12),
        EmptyCard(
          kind: 'file',
          title: docs.isEmpty ? tr('No documents yet') : tr('Nothing uploaded yet'),
          message: tr('Documents the tenant uploads from their app appear here for you to verify.'),
        ),
      ];
    }
    return [
      const SizedBox(height: 12),
      HmList(children: [
        for (final (d, key, s) in rows)
          HmListItem(
            leading: HmTile(
              icon: 'file',
              tone: switch (s.status) { 'verified' => Tone.green, 'rejected' => Tone.red, _ => Tone.amber },
            ),
            title: _slotLabels[key] ?? key,
            subtitle: s.status == 'rejected' && (s.notes ?? '').isNotEmpty ? s.notes! : tr('No. {0}', [s.documentNumber]),
            trailing: StatusBadge(s.status ?? 'pending'),
            onTap: () async {
              final providers = context.providers;
              await hmPush(context, KycDetailScreen(documentId: d.id, slot: key));
              providers.invalidate(kycDocumentsProvider);
            },
          ),
      ]),
    ];
  }
}

class _HeaderSkeleton extends StatelessWidget {
  const _HeaderSkeleton();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Column(children: [
          Skeleton(width: 84, height: 84, circle: true),
          SizedBox(height: 14),
          Skeleton(width: 180, height: 22),
          SizedBox(height: 8),
          Skeleton(width: 120, height: 12),
          SizedBox(height: 28),
          SkeletonList(rows: 4, header: false),
        ]),
      );
}
