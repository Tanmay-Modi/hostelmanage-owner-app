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
import '../open_money.dart';
import 'add_edit_tenant_screen.dart';
import 'tenants_screen.dart';

final _tenantDetailProvider = FutureProvider.autoDispose.family((ref, String id) {
  return ref.watch(tenantRepositoryProvider).get(id);
});

const kIdProofTypes = {
  'aadhaar': 'Aadhaar Card',
  'pan': 'PAN Card',
  'passport': 'Passport',
  'voter_id': 'Voter ID',
  'driving_license': 'Driving License',
  'college_id': 'College ID',
  'company_id': 'Company ID',
  'selfie': 'Selfie with Aadhaar',
};

const _slotLabels = {
  'aadhaar_front': 'Aadhaar (front)',
  'aadhaar_back': 'Aadhaar (back)',
  'pan': 'PAN card',
  'passport': 'Passport',
  'voter_id': 'Voter ID',
  'driving_license': 'Driving licence',
  'college_id': 'College ID',
  'company_id': 'Company ID',
  'selfie': 'Selfie with Aadhaar',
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
      if (mounted) showToast(context, 'Tenant details saved');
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

  bool _checkingOut = false;

  Future<void> _checkout(Tenant tenant) async {
    if (_checkingOut) return;
    final booking = tenant.activeBooking!;
    final ok = await confirmDialog(context, title: 'Check out today?',
        message: 'Confirm that ${tenant.name} has left room ${booking.roomNumber}. This releases the bed. Settle any deposit separately.',
        ok: 'Check out', icon: 'exit');
    if (!mounted || ok != true || _checkingOut) return;
    setState(() => _checkingOut = true);
    try {
      await ref.read(bookingRepositoryProvider).checkout(booking.id);
      if (!mounted) return;
      ref.invalidate(tenantsProvider);
      ref.invalidate(roomsProvider);
      ref.invalidate(bedsProvider);
      ref.invalidate(availableBedsProvider);
      ref.invalidate(_tenantDetailProvider(widget.tenantId));
      final told = await tellOpenMoney(context, tenantId: tenant.id, tenantName: tenant.name, roomNumber: booking.roomNumber);
      if (mounted && !told) showToast(context, 'Checkout recorded');
    } catch (_) {
      if (mounted) showToast(context, 'Checkout failed. Refresh and verify the booking.', kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _checkingOut = false);
    }
  }

  Future<void> _sendReminder(Tenant t) async {
    final ok = await confirmDialog(context, title: 'Send payment reminder?', message: '${t.name} will receive a WhatsApp payment reminder.', ok: 'Send', icon: 'chat');
    if (ok != true || !mounted) return;
    try {
      final propertyId = await ref.read(myFirstPropertyIdProvider.future);
      if (propertyId == null || !mounted) return;
      await ref.read(paymentRepositoryProvider).remind(propertyId, tenantId: t.id);
      if (mounted) showToast(context, 'Reminder sent to ${t.name}');
    } catch (e) {
      if (mounted) showToast(context, 'Failed to send reminder', kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(_tenantDetailProvider(widget.tenantId));
    final t = async.valueOrNull;
    return HmScreen(
      title: t?.name ?? 'Tenant',
      large: false,
      hideTabBar: true,
      backLabel: 'Tenants',
      onRefresh: () async {
        ref.invalidate(_tenantDetailProvider(widget.tenantId));
        ref.invalidate(paymentsProvider);
        await ref.read(_tenantDetailProvider(widget.tenantId).future);
      },
      right: [
        if (t != null && tenantStay(t) != 'left') HmIconButton(icon: 'edit', onTap: () => _edit(t), semanticLabel: 'Edit tenant'),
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
            onPressed: _checkingOut ? null : () => _checkout(t),
            child: Text(_checkingOut ? 'Checking out…' : 'Check out tenant'),
          ),
      ],
    );
  }

  List<Widget> _body(BuildContext context, Tenant t) {
    final c = context.c;
    final payments = ref.watch(paymentsProvider).valueOrNull ?? const <Payment>[];
    final rent = tenantRent(t.name, t.activeBooking?.roomNumber, payments);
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
              [if (b != null) 'Room ${b.roomNumber}' else 'No active booking', if ((t.phone ?? '').isNotEmpty) fmtPhone(t.phone!)].join(' · '),
              textAlign: TextAlign.center,
              style: T.small(context, color: c.text2),
            ),
            const SizedBox(height: 8),
            Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
              if (st != null) StatusBadge(st),
              kycOk ? const HmBadge('KYC verified', tone: Tone.green, icon: 'shield') : const HmBadge('KYC incomplete', tone: Tone.amber, icon: 'idcard'),
              if (!t.isActive) const StatusBadge('inactive'),
            ]),
          ]),
        ),
      ),
      if (active) ...[
        const SizedBox(height: 20),
        Row(children: [
          actBtn('rupee', 'Payment', () => _payment(t)),
          const SizedBox(width: 6),
          actBtn('receipt', 'Invoice', () => _invoice(t)),
          const SizedBox(width: 6),
          actBtn('chat', 'Remind', () => _sendReminder(t)),
          const SizedBox(width: 6),
          actBtn('edit', 'Edit', () => _edit(t)),
        ]),
      ],
      const SizedBox(height: 20),
      HmSegmented<String>(
        value: _tab,
        onChanged: (v) => setState(() => _tab = v),
        options: const [('overview', 'Overview'), ('payments', 'Payments'), ('docs', 'Documents')],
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
            Row(children: [Expanded(child: title('Rent')), if (st != null) StatusBadge(st)]),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(st == 'paid' ? '${kFullMonths[now.month - 1]} rent paid' : 'Outstanding', style: T.label(context)),
                  const SizedBox(height: 4),
                  Text(inr(st == 'paid' ? rent.paidFor(thisMonth()) : rent.balance), style: T.moneyXl(context, color: st == 'overdue' ? c.danger : null)),
                ]),
              ),
              if (st != 'paid') HmButton(label: 'Record', icon: 'rupee', size: BtnSize.sm, onTap: () => _payment(t)),
            ]),
            const SizedBox(height: 12),
            KvList([
              ('Monthly rent', inr(b.monthlyRent)),
              if (rent.nextDue != null) ('Next due', dfmt(rent.nextDue!, year: true)),
              for (final p in rent.partPaid) ('Part paid', '${inr(receivedAmount(p))} of ${inr(p.amount)}'),
              ('Rent paid', inr(rent.totalPaid)),
              if (rent.depositPaid > 0) ('Deposit paid', inr(rent.depositPaid)),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        HmCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            title('Stay'),
            const SizedBox(height: 8),
            KvList([
              (
                'Room',
                room == null
                    ? 'Room ${b.roomNumber}'
                    : GestureDetector(
                        onTap: () => hmPush(context, RoomDetailScreen(roomId: room.id)),
                        child: Text('Room ${b.roomNumber}', style: hmText(14.5, w: 600, color: c.primary)),
                      ),
              ),
              if (room != null) ('Room type', '${room.typeLabel}${room.isAc ? ' · AC' : ''}'),
              ('Checked in', dstr(b.checkIn, year: true)),
            ]),
          ]),
        ),
      ],
      const SizedBox(height: 12),
      HmCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          title('Personal'),
          const SizedBox(height: 8),
          KvList([
            ('Mobile', (t.phone ?? '').isEmpty ? '—' : fmtPhone(t.phone!)),
            ('Email', t.email.isEmpty ? '—' : t.email),
            if ((t.dateOfBirth ?? '').isNotEmpty) ('Date of birth', dstr(t.dateOfBirth, year: true)),
            if ((t.idProofType ?? '').isNotEmpty) ('ID proof', kIdProofTypes[t.idProofType] ?? t.idProofType),
            if ((t.idProofNumber ?? '').isNotEmpty) ('ID number', t.idProofNumber),
            if ((t.permanentAddress ?? '').isNotEmpty) ('Address', t.permanentAddress),
            if (t.createdAt.isNotEmpty) ('Joined', dstr(t.createdAt, year: true)),
          ]),
        ]),
      ),
      const SizedBox(height: 12),
      HmCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          title('Emergency contact'),
          const SizedBox(height: 12),
          Row(children: [
            const HmTile(icon: 'user', tone: Tone.slate),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text((t.emergencyContactName ?? '').isEmpty ? 'Not added' : t.emergencyContactName!, style: hmText(15, w: 600, color: c.text)),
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
    final async = ref.watch(paymentsProvider);
    if (!async.hasValue) {
      return [const SizedBox(height: 12), if (async.hasError) ErrorCard(what: 'payments', onRetry: () => ref.invalidate(paymentsProvider)) else const SkeletonList(rows: 4, header: false)];
    }
    final pays = rent.payments;
    if (pays.isEmpty) {
      return [
        const SizedBox(height: 12),
        EmptyCard(
          kind: 'pay',
          title: 'No payment history',
          message: 'Payments you record for this tenant will appear here.',
          action: tenantIsActive(t) ? HmButton(label: 'Record payment', size: BtnSize.sm, onTap: () => _payment(t)) : null,
        ),
      ];
    }
    return [
      const SizedBox(height: 12),
      HmCard(
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Rent paid', style: T.label(context)),
              const SizedBox(height: 4),
              Text(inr(rent.totalPaid), style: T.moneyL(context)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('Payments', style: T.label(context)),
            const SizedBox(height: 4),
            Text('${pays.where(isReceived).length}', style: T.moneyL(context)),
          ]),
        ]),
      ),
      if (rent.balance > 0) ...[
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('${inr(rent.balance)} outstanding across ${plural(rent.unpaid.length, 'record')}', style: T.xs(context, color: c.text2)),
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
    final docs = async.value!.where((d) => d.tenantName == t.name).toList();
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
          title: docs.isEmpty ? 'No documents yet' : 'Nothing uploaded yet',
          message: 'Documents the tenant uploads from their app appear here for you to verify.',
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
            subtitle: s.status == 'rejected' && (s.notes ?? '').isNotEmpty ? s.notes! : 'No. ${s.documentNumber}',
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
