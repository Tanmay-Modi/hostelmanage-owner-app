import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/bed.dart';
import '../../../data/models/tenant.dart';
import '../../../shared/ui/ui.dart';
import '../../tenants/screens/add_edit_tenant_screen.dart';
import '../screens/bed_detail_screen.dart';
import '../../../core/l10n/l10n.dart';

/// Reloads everything that shows who lives where, after a bed changed hands.
void refreshOccupancy(ProviderContainer container) {
  for (final p in [bedsProvider, availableBedsProvider, roomsProvider, tenantsProvider, paymentsProvider, propertyReportProvider]) {
    container.invalidate(p);
  }
}

enum _Fill { existing, add, details }

/// What to do with a free bed: give it to a tenant of this hostel, or add a
/// new tenant straight into it. [onChanged] runs once the screen it opens is
/// done.
Future<void> showFreeBedSheet(BuildContext context, Bed bed, {required VoidCallback onChanged}) async {
  final choice = await showHmSheet<_Fill>(
    context,
    title: tr('Room {0} · Bed {1}', [bed.roomNumber, bed.bedCode]),
    builder: (ctx) => HmList(inSheet: true, children: [
      HmListItem(
        leading: const HmTile(icon: 'users', tone: Tone.blue),
        title: tr('Assign existing tenant'),
        subtitle: tr('Someone already on your list, without a bed'),
        chevron: true,
        onTap: () => Navigator.of(ctx).pop(_Fill.existing),
      ),
      HmListItem(
        leading: const HmTile(icon: 'userPlus', tone: Tone.green),
        title: tr('Add new tenant'),
        subtitle: tr('They get this bed as soon as you save'),
        chevron: true,
        onTap: () => Navigator.of(ctx).pop(_Fill.add),
      ),
      HmListItem(
        leading: const HmTile(icon: 'bed', tone: Tone.slate),
        title: tr('Bed details'),
        chevron: true,
        onTap: () => Navigator.of(ctx).pop(_Fill.details),
      ),
    ]),
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _Fill.existing:
      await assignExistingTenant(context, bed);
    case _Fill.add:
      await addTenantToBed(context, bed);
    case _Fill.details:
      await hmPush(context, BedDetailScreen(bedId: bed.id));
  }
  onChanged();
}

Future<bool> addTenantToBed(BuildContext context, Bed bed) async =>
    await hmPush<bool>(context, AddEditTenantScreen(bed: bed), form: true) ?? false;

Future<bool> assignExistingTenant(BuildContext context, Bed bed) async {
  final container = context.providers;
  final List<Tenant> tenants;
  try {
    // Fresh, so someone who just got a bed elsewhere isn't offered.
    container.invalidate(tenantsProvider);
    tenants = (await container.read(tenantsProvider.future)).where((t) => t.isActive && t.canAssignBed).toList();
  } catch (e) {
    if (context.mounted) showToast(context, friendlyError(e), kind: ToastKind.error);
    return false;
  }
  if (!context.mounted) return false;
  if (tenants.isEmpty) {
    showToast(context, tr('Every tenant already has a bed. Choose “Add new tenant” instead.'), kind: ToastKind.warn);
    return false;
  }

  final tenant = await showHmSheet<Tenant>(
    context,
    title: tr('Who gets bed {0}?', [bed.bedCode]),
    builder: (ctx) => HmList(inSheet: true, children: [
      for (final t in tenants)
        HmListItem(
          leading: HmAvatar(name: t.name, size: 40, fontSize: 14),
          title: t.name,
          subtitle: t.phone,
          chevron: true,
          onTap: () => Navigator.of(ctx).pop(t),
        ),
    ]),
  );
  if (tenant == null || !context.mounted) return false;

  final ok = await runGuarded(
    context,
    () => container.read(bedRepositoryProvider).assign(bed.id, tenant.id),
    success: tr('{0} now has bed {1}', [tenant.name, bed.bedCode]),
  );
  // Also on failure: the usual reason is that someone else took the bed.
  refreshOccupancy(container);
  return ok;
}
