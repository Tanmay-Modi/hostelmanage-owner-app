import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/data_providers.dart';
import '../../shared/ui/ui.dart';
import '../payments/payment_math.dart';
import '../../core/l10n/l10n.dart';

/// After a check-out: tells the owner which money is still open between them and
/// the tenant. Only for a server that can't settle it from the app yet.
/// Returns false, without showing anything, when nothing is open.
Future<bool> tellOpenMoney(BuildContext context, {required String tenantId, required String tenantName, required String roomNumber}) async {
  final providers = context.providers;
  final nav = Navigator.of(context);
  String? message;
  try {
    final (unpaid, held) = await (
      _unpaid(providers, tenantId, tenantName, roomNumber),
      _depositHeld(providers, tenantId, tenantName),
    ).wait;
    final open = [
      if (unpaid > 0) tr('{0} is still unpaid', [inr(unpaid)]),
      if (held > 0) tr('{0} of the deposit is still held', [inr(held)]),
    ];
    if (open.isEmpty) return false;
    message = tr('{0}. Please settle this on the website: open “Money still open” in the notifications there.', [open.join(tr(' and '))]);
  } catch (_) {
    // The check-out itself worked, so this must not look like a failure.
    message = tr('We couldn’t look up the bills and the deposit. Please check on the website whether money is still open.');
  }
  if (nav.mounted) fire(showSuccessSheet(nav.context, title: tr('{0} is checked out', [tenantName]), message: message));
  return true;
}

Future<double> _unpaid(ProviderContainer providers, String tenantId, String tenantName, String roomNumber) async {
  providers.invalidate(paymentsProvider); // a payment may have come in since the list was loaded
  final payments = providers.listen(paymentsProvider.future, (_, _) {});
  try {
    return leftTotal(tenantRent(tenantId, tenantName, roomNumber, await payments.read()).payments.where(canBePaid));
  } finally {
    payments.close();
  }
}

Future<double> _depositHeld(ProviderContainer providers, String tenantId, String tenantName) async {
  final deposits = providers.read(depositRepositoryProvider);
  // The list has no tenant id and no amount left; only the deposit itself has.
  final maybe = (await deposits.list()).where((d) => d.tenantName == tenantName && d.status != 'refunded');
  final found = await Future.wait(maybe.map((d) => deposits.get(d.id)));
  return found.where((d) => d.tenantId == tenantId).fold<double>(0, (s, d) => s + (d.refundableAmount ?? d.amount));
}
