import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/staff.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/app_toast.dart';
import 'staff_form_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class StaffScreen extends ConsumerStatefulWidget {
  const StaffScreen({super.key});

  @override
  ConsumerState<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends ConsumerState<StaffScreen> {
  String? _busyId;

  Future<void> _delete(Staff staff) async {
    final confirmed = await confirmDelete(context, title: 'Remove ${staff.fullName}?');
    if (!confirmed) return;

    setState(() => _busyId = staff.id);
    try {
      await ref.read(staffRepositoryProvider).delete(staff.id);
      ref.invalidate(staffProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      AppToast.show(context, e.displayMessage, kind: ToastKind.error);
    } catch (e) {
      if (!mounted) return;
      AppToast.show(context, friendlyErrorMessage(e, 'Could not remove staff member.'), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final staffAsync = ref.watch(staffProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Staff')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const StaffFormScreen()));
          if (saved == true) ref.invalidate(staffProvider);
        },
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(staffProvider.future),
        child: AsyncListView<Staff>(
          asyncValue: staffAsync,
          emptyIcon: LucideIcons.badge_check,
          emptyMessage: 'No staff members yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, staff) {
            final isBusy = _busyId == staff.id;
            return AppListCard(
              leading: const AppListIcon(icon: LucideIcons.badge_check),
              title: staff.fullName,
              subtitle: '${staff.role}${staff.phone != null ? ' · ${staff.phone}' : ''}',
              trailing: isBusy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : IconButton(
                      icon: const Icon(LucideIcons.trash, size: 20),
                      onPressed: () => _delete(staff),
                    ),
            );
          },
        ),
      ),
    );
  }
}
