import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/floor.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/app_toast.dart';
import 'floor_form_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class FloorsScreen extends ConsumerWidget {
  const FloorsScreen({super.key});

  Future<void> _openForm(BuildContext context, WidgetRef ref, {Floor? floor}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => FloorFormScreen(floor: floor)),
    );
    if (saved == true) ref.invalidate(floorsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final floorsAsync = ref.watch(floorsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Floors')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(floorsProvider.future),
        child: AsyncListView<Floor>(
          asyncValue: floorsAsync,
          emptyIcon: LucideIcons.layers,
          emptyMessage: 'No floors yet. Tap + to add one.',
          separator: false,
          itemBuilder: (context, floor) => AppListCard(
            leading: const AppListIcon(icon: LucideIcons.layers, color: Colors.indigo),
            title: floor.label,
            subtitle: '${floor.roomCount} room${floor.roomCount == 1 ? '' : 's'}'
                '${floor.totalRooms != null ? ' of ${floor.totalRooms}' : ''}',
            onTap: () => _openForm(context, ref, floor: floor),
            trailing: PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'edit') {
                  await _openForm(context, ref, floor: floor);
                  return;
                }
                final confirmed = await confirmDelete(context, title: 'Delete "${floor.label}"?');
                if (!confirmed) return;
                try {
                  await ref.read(floorRepositoryProvider).delete(floor.id);
                  ref.invalidate(floorsProvider);
                } on ApiException catch (e) {
                  if (!context.mounted) return;
                  AppToast.show(context, e.displayMessage, kind: ToastKind.error);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
