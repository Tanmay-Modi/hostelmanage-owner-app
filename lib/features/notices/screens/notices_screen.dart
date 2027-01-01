import 'package:flutter/material.dart';
import '../../../shared/ui/hm_scaffold.dart' show HmPageRoute;
import '../../../shared/ui/hm_core.dart' show HmIcon;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/notice.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/confirm_delete.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_chip.dart';
import 'notice_form_screen.dart';
import '../../../core/l10n/l10n.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(tr('Notices'))),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final providers = context.providers;
          final posted = await Navigator.of(context).push<bool>(HmPageRoute(hideTabBar: true, builder: (_) => const NoticeFormScreen()));
          if (posted == true) providers.invalidate(noticesProvider);
        },
        child: const HmIcon('plus'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(noticesProvider.future),
        child: AsyncListView<Notice>(
          asyncValue: noticesAsync,
          onLoadMore: () => ref.read(noticesProvider.notifier).loadMore(),
          emptyIcon: Icons.campaign_outlined,
          emptyMessage: tr('No notices posted yet. Tap + to post one.'),
          separator: false,
          itemBuilder: (context, notice) => AppListCard(
            leading: const AppListIcon(icon: Icons.campaign_outlined),
            title: notice.title,
            subtitle: tr('{0} · {1} priority', [noticeTypes[notice.type] ?? notice.type, noticePriorities[notice.priority] ?? notice.priority]),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusChip(label: notice.isExpired ? 'Expired' : notice.status, color: statusColor(notice.isExpired ? 'expired' : notice.status)),
                IconButton(
                  icon: const HmIcon('trash', size: 20),
                  onPressed: () async {
                    final providers = context.providers;
                    final confirmed = await confirmDelete(context, title: tr('Delete this notice?'));
                    if (!confirmed) return;
                    await ref.read(noticeRepositoryProvider).delete(notice.id);
                    providers.invalidate(noticesProvider);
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
