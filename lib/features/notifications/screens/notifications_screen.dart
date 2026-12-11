import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/app_notification.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/empty_state.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    Future<void> onTapNotification(AppNotification notification) async {
      if (!notification.isRead) {
        await ref.read(notificationRepositoryProvider).markRead(notification.id);
        ref.invalidate(notificationsProvider);
        ref.invalidate(unreadNotificationCountProvider);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(notificationRepositoryProvider).markAllRead();
              ref.invalidate(notificationsProvider);
              ref.invalidate(unreadNotificationCountProvider);
            },
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(notificationsProvider.future),
        child: AsyncListView<AppNotification>(
          asyncValue: notificationsAsync,
          emptyIcon: Icons.notifications_none,
          emptyMessage: 'No notifications yet.',
          separator: false,
          itemBuilder: (context, notification) => AppListCard(
            highlighted: !notification.isRead,
            leading: AppListIcon(
              icon: notification.isRead ? Icons.notifications_none : Icons.notifications_active,
              color: notification.isRead ? AppColors.textSecondary : AppColors.primary,
            ),
            title: notification.title,
            titleStyle: TextStyle(fontWeight: notification.isRead ? FontWeight.normal : FontWeight.w700),
            subtitle: notification.description,
            onTap: () => onTapNotification(notification),
          ),
        ),
      ),
    );
  }
}
