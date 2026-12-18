import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/staff.dart';
import '../../../shared/ui/ui.dart';
import 'staff_form_screen.dart';

/// `SCREENS.staff`.
class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final providers = context.providers;
    final saved = await hmPush<bool>(context, const StaffFormScreen(), form: true);
    if (saved == true) providers.invalidate(staffProvider);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Staff s) async {
    final providers = context.providers;
    closeSwipes();
    final ok = await confirmDialog(context, title: 'Remove ${s.fullName}?', message: 'They will be removed from your staff list.', ok: 'Remove', icon: 'trash');
    if (!ok || !context.mounted) return;
    final done = await runGuarded(context, () => ref.read(staffRepositoryProvider).delete(s.id), success: '${s.fullName} removed');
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
        title: 'No staff added',
        message: 'Add your warden, cook and security to keep track of your team.',
        action: HmButton(label: 'Add staff', size: BtnSize.sm, onTap: () => _add(context, ref)),
      );
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        HmList(children: [
          for (final s in list)
            SwipeRow(
              actions: [SwipeAction(icon: 'trash', label: 'Remove', color: SwipeAction.red, onTap: () => _remove(context, ref, s))],
              child: HmListItem(
                leading: HmAvatar(name: s.fullName),
                title: s.fullName,
                subtitle: [s.role, if ((s.department ?? '').isNotEmpty) s.department!, if ((s.phone ?? '').isNotEmpty) fmtPhone(s.phone!)].join(' · '),
                trailing: HmBadge(s.status == 'active' ? 'Active' : (s.status.isEmpty ? '—' : '${s.status[0].toUpperCase()}${s.status.substring(1)}'), tone: s.status == 'active' ? Tone.green : Tone.slate),
              ),
            ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text('Swipe left on a row to remove a staff member.', style: T.xs(context, color: c.text2)),
        ),
      ]);
    }

    return HmScreen(
      title: 'Staff',
      hideTabBar: true,
      subtitle: async.hasValue && list.isNotEmpty ? Text('$active of ${list.length} active') : null,
      right: [HmIconButton(icon: 'plus', iconSize: 24, sw: 2, onTap: () => _add(context, ref), semanticLabel: 'Add staff')],
      onRefresh: () async {
        ref.invalidate(staffProvider);
        await ref.read(staffProvider.future);
      },
      children: [body],
    );
  }
}
