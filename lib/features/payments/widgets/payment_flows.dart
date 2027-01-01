import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/payment.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/ui/ui.dart';
import '../screens/record_payment_screen.dart';
import '../../../core/l10n/l10n.dart';

/// `A.recordPayment` entry point. Payments are recorded against a tenant's
/// active booking, so without a tenant we first ask which one.
///
/// Works through the app's [ProviderContainer] (read while [context] is
/// mounted) instead of a caller's `WidgetRef`, which is unusable once the
/// calling widget, such as the "Create new" sheet, is disposed.
///
/// With a [bill] the money goes to exactly that bill.
Future<void> recordPaymentFlow(BuildContext context, {Tenant? tenant, Payment? bill}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  if (bill?.bookingId != null) {
    await hmPush(
      context,
      RecordPaymentScreen(bookingId: bill!.bookingId!, tenantId: bill.tenantId ?? '', tenantName: bill.tenantName, roomNumber: bill.roomNumber, suggestedAmount: tenant?.activeBooking?.monthlyRent, bill: bill),
      form: true,
    );
    container.invalidate(paymentsProvider);
    container.invalidate(propertyReportProvider);
    return;
  }
  var t = tenant;
  if (t == null) {
    t = await showHmSheet<Tenant>(context, title: tr('Record payment'), builder: (_) => const _TenantPicker());
    if (t == null || !context.mounted) return;
  }
  final b = t.activeBooking;
  if (b == null) {
    showToast(context, tr('{0} has no active booking', [t.name]), kind: ToastKind.error);
    return;
  }
  await hmPush(context, RecordPaymentScreen(bookingId: b.id, tenantId: t.id, tenantName: t.name, roomNumber: b.roomNumber, suggestedAmount: b.monthlyRent), form: true);
  container.invalidate(paymentsProvider);
  container.invalidate(propertyReportProvider);
}

class _TenantPicker extends ConsumerStatefulWidget {
  const _TenantPicker();
  @override
  ConsumerState<_TenantPicker> createState() => _TenantPickerState();
}

class _TenantPickerState extends ConsumerState<_TenantPicker> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final async = ref.watch(tenantsProvider);
    final all = (async.valueOrNull ?? const <Tenant>[]).where((t) => t.activeBooking != null).toList()..sort((a, b) => a.name.compareTo(b.name));
    final q = _q.trim().toLowerCase();
    final list = q.isEmpty ? all : all.where((t) => t.name.toLowerCase().contains(q) || (t.phone ?? '').contains(q) || t.activeBooking!.roomNumber.toLowerCase().contains(q)).toList();
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      HmSearchField(hint: tr('Search tenant or room'), onChanged: (v) => setState(() => _q = v)),
      const SizedBox(height: 12),
      if (!async.hasValue)
        const SkeletonList(rows: 4, header: false)
      else if (list.isEmpty)
        EmptyState(kind: 'search', title: tr('No tenants found'), message: q.isEmpty ? tr('Tenants with an active booking appear here.') : tr('Nothing matches “{0}”.', [_q]))
      else
        HmList(inSheet: true, children: [
          for (final t in list.take(60))
            HmListItem(
              leading: HmAvatar(name: t.name, size: 34, fontSize: 12.5),
              title: t.name,
              subtitle: tr('Room {0} · {1}/mo', [t.activeBooking!.roomNumber, inr(t.activeBooking!.monthlyRent)]),
              trailing: HmIcon('right', size: 18, color: c.text3),
              onTap: () => Navigator.of(context).pop(t),
            ),
        ]),
    ]);
  }
}
