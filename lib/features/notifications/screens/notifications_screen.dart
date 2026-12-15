import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/app_notification.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/app_toast.dart';
import '../../../shared/widgets/empty_state.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _markingAllRead = false;

  Future<void> _onTapNotification(AppNotification notification) async {
    if (notification.isRead) return;
    try {
      await ref.read(notificationRepositoryProvider).markRead(notification.id);
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationCountProvider);
    } catch (e) {
      if (!mounted) return;
      AppToast.show(context, friendlyErrorMessage(e, 'Could not mark notification as read.'), kind: ToastKind.error);
    }
  }

  Future<void> _markAllRead() async {
    setState(() => _markingAllRead = true);
    try {
      await ref.read(notificationRepositoryProvider).markAllRead();
      ref.invalidate(notificationsProvider);
      ref.invalidate(unreadNotificationCountProvider);
    } catch (e) {
      if (!mounted) return;
      AppToast.show(context, friendlyErrorMessage(e, 'Could not mark all notifications as read.'), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _markingAllRead = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: _markingAllRead ? null : _markAllRead,
            child: _markingAllRead
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Mark all read'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(notificationsProvider.future),
        child: AsyncListView<AppNotification>(
          asyncValue: notificationsAsync,
          emptyIcon: LucideIcons.bell,
          emptyMessage: 'No notifications yet.',
          separator: false,
          itemBuilder: (context, notification) => AppListCard(
            highlighted: !notification.isRead,
            leading: AppListIcon(
              icon: notification.isRead ? LucideIcons.bell : LucideIcons.bell_ring,
              color: notification.isRead ? context.colors.textSecondary : context.colors.primary,
            ),
            title: notification.title,
            titleStyle: TextStyle(fontWeight: notification.isRead ? FontWeight.normal : FontWeight.w700),
            subtitle: notification.description,
            onTap: () => _onTapNotification(notification),
          ),
        ),
      ),
    );
  }
}
