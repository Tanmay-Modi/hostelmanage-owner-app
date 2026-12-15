import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/notice.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'notice_form_screen.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notices')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final posted = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const NoticeFormScreen()));
          if (posted == true) ref.invalidate(noticesProvider);
        },
        child: const Icon(LucideIcons.plus),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(noticesProvider.future),
        child: AsyncListView<Notice>(
          asyncValue: noticesAsync,
          emptyIcon: LucideIcons.megaphone,
          emptyMessage: 'No notices posted yet. Tap + to post one.',
          separator: false,
          itemBuilder: (context, notice) => AppListCard(
            leading: const AppListIcon(icon: LucideIcons.megaphone),
            title: notice.title,
            subtitle: '${noticeTypes[notice.type] ?? notice.type} · ${noticePriorities[notice.priority] ?? notice.priority} priority',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusChip(label: notice.isExpired ? 'Expired' : notice.status, color: statusColor(context, notice.isExpired ? 'expired' : notice.status)),
                IconButton(
                  icon: const Icon(LucideIcons.trash, size: 20),
                  onPressed: () async {
                    final confirmed = await confirmDelete(context, title: 'Delete this notice?');
                    if (!confirmed) return;
                    await ref.read(noticeRepositoryProvider).delete(notice.id);
                    ref.invalidate(noticesProvider);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
