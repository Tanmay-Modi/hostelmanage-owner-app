import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/staff.dart';
import '../../../shared/ui/ui.dart';
import 'staff_form_screen.dart';
import '../../../core/l10n/l10n.dart';

/// `SCREENS.staff`.
class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) => _edit(context, null);

  Future<void> _edit(BuildContext context, Staff? staff) async {
    final providers = context.providers;
    closeSwipes();
    final saved = await hmPush<bool>(context, StaffFormScreen(staff: staff), form: true);
    if (saved != true) return;
    providers.invalidate(staffProvider);
    if (context.mounted) showToast(context, tr('Saved'));
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Staff s) async {
    final providers = context.providers;
    closeSwipes();
    final ok = await confirmDialog(context, title: tr('Remove {0}?', [s.fullName]), message: tr('They will be removed from your staff list.'), ok: tr('Remove'), icon: 'trash');
    if (!ok || !context.mounted) return;
    final done = await runGuarded(context, () => ref.read(staffRepositoryProvider).delete(s.id), success: tr('{0} removed', [s.fullName]));
    if (done) providers.invalidate(staffProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final async = ref.watch(staffProvider);
    final list = async.valueOrNull ?? const <Staff>[];
    final active = list.where((s) => s.status == 'active').length;

    Widget body;
    if (async.isLoading && !async.hasValue) {
      body = const SkeletonList(rows: 5, header: false);
    } else if (async.hasError && !async.hasValue) {
      body = ErrorCard(what: 'staff', onRetry: () => ref.invalidate(staffProvider));
    } else if (list.isEmpty) {
      body = EmptyCard(
        kind: 'users',
        title: tr('No staff added'),
        message: tr('Add your warden, cook and security to keep track of your team.'),
        action: HmButton(label: tr('Add staff'), size: BtnSize.sm, onTap: () => _add(context, ref)),
      );
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HmList(children: [
          for (final s in list)
            SwipeRow(
              actions: [SwipeAction(icon: 'trash', label: tr('Remove'), color: SwipeAction.red, onTap: () => _remove(context, ref, s))],
              child: HmListItem(
                onTap: () => _edit(context, s),
                leading: HmAvatar(name: s.fullName),
                title: s.fullName,
                subtitle: [s.role, if ((s.department ?? '').isNotEmpty) s.department!, if ((s.phone ?? '').isNotEmpty) fmtPhone(s.phone!), if (!s.appAccess) tr('No app access')].join(' · '),
                trailing: HmBadge(s.status == 'active' ? tr('Active') : (s.status.isEmpty ? '—' : '${s.status[0].toUpperCase()}${s.status.substring(1)}'), tone: s.status == 'active' ? Tone.green : Tone.slate),
              ),
            ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(tr('Tap a name to change their details or app access. Swipe left to remove them.'), style: T.xs(context, color: c.text2)),
        ),
      ]);
    }

    return HmScreen(
      title: tr('Staff'),
      hideTabBar: true,
      subtitle: async.hasValue && list.isNotEmpty ? Text(tr('{0} of {1} active', [active, list.length])) : null,
      right: [HmIconButton(icon: 'plus', iconSize: 24, sw: 2, onTap: () => _add(context, ref), semanticLabel: tr('Add staff'))],
      onRefresh: () async {
        ref.invalidate(staffProvider);
        await ref.read(staffProvider.future);
      },
      children: [body],
    );
  }
}
