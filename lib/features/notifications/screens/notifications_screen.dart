import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../data/models/app_notification.dart';
import '../../../shared/ui/ui.dart';
import '../../dashboard/screens/dashboard_screen.dart' show notificationIcon;
import '../../../core/l10n/l10n.dart';

/// Prototype `SCREENS.notifications`.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  void _invalidate(WidgetRef ref) {
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadNotificationCountProvider);
  }

  Future<void> _markRead(BuildContext context, WidgetRef ref, AppNotification n) async {
    if (n.isRead) return;
    if (await runGuarded(context, () => ref.read(notificationRepositoryProvider).markRead(n.id))) _invalidate(ref);
  }

  /// Marks it read and opens what it is about.
  void _open(BuildContext context, WidgetRef ref, AppNotification n) {
    fire(_markRead(context, ref, n));
    ref.read(sessionControllerProvider.notifier).openNotification(n.actionRoute, n.actionId, hostelId: n.hostelId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final async = ref.watch(notificationsProvider);
    final ns = [...?async.valueOrNull]..sort((a, b) => (parseDate(b.createdAt) ?? DateTime(0)).compareTo(parseDate(a.createdAt) ?? DateTime(0)));
    final un = ns.where((n) => !n.isRead).length;
    final now = DateTime.now();
    bool isToday(AppNotification n) {
      final d = parseDate(n.createdAt);
      return d != null && d.year == now.year && d.month == now.month && d.day == now.day;
    }

    final today = ns.where(isToday).toList();
    final earlier = ns.where((n) => !isToday(n)).toList();

    Widget row(AppNotification n) {
      final ic = notificationIcon(n);
      final at = parseDate(n.createdAt);
      final item = Stack(children: [
        HmListItem(
          alignTop: true,
          leading: HmTile(icon: ic.$1, tone: ic.$2, iconSize: 19),
          titleWidget: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(n.title, style: hmText(15, w: n.isRead ? 500 : 700, height: 1.3, color: c.text))),
            const SizedBox(width: 8),
            if (at != null) Text(ago(at), style: T.xs(context, color: c.text2)),
          ]),
          subtitle: n.hostelName == null ? n.description : '${n.description}\n${n.hostelName}',
          onTap: () => _open(context, ref, n),
        ),
        if (!n.isRead)
          Positioned(left: 5, top: 26, child: Semantics(label: tr('Unread'), child: Container(width: 8, height: 8, decoration: BoxDecoration(color: c.primaryBtn, shape: BoxShape.circle)))),
      ]);
      if (n.isRead) return item;
      return SwipeRow(actions: [
        SwipeAction(icon: 'check', label: tr('Read'), color: SwipeAction.blue, onTap: () => _markRead(context, ref, n)),
      ], child: item);
    }

    return HmScreen(
      title: tr('Notifications'),
      subtitle: async.hasValue ? Text(un > 0 ? tr('{0} unread', [un]) : tr('You’re all caught up')) : null,
      right: [
        if (un > 0)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final ok = await runGuarded(context, () => ref.read(notificationRepositoryProvider).markAllRead(), success: tr('All notifications marked as read'));
              if (ok) _invalidate(ref);
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              child: Text(tr('Mark all read'), style: hmText(13, w: 600, color: c.primary)),
            ),
          ),
      ],
      onRefresh: () async {
        _invalidate(ref);
        await ref.read(notificationsProvider.future);
      },
      children: [
        if (!async.hasValue && async.isLoading)
          const SkeletonList(rows: 5, header: false)
        else if (async.hasError && !async.hasValue)
          ErrorCard(what: 'notifications', onRetry: () => _invalidate(ref))
        else if (ns.isEmpty)
          EmptyCard(kind: 'bell', title: tr('No notifications'), message: tr('Rent payments, gate pass requests and complaints will show up here.'))
        else ...[
          if (today.isNotEmpty) ...[
            GroupLabel(tr('Today'), margin: EdgeInsets.fromLTRB(4, 4, 4, 8)),
            HmList(children: [for (final n in today) row(n)]),
          ],
          if (earlier.isNotEmpty) ...[
            GroupLabel(tr('Earlier'), margin: EdgeInsets.fromLTRB(4, today.isEmpty ? 4 : 20, 4, 8)),
            HmList(children: [for (final n in earlier) row(n)]),
          ],
          if (un > 0)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(tr('Swipe left on a notification to mark it read'), textAlign: TextAlign.center, style: T.xs(context, color: c.text2)),
            ),
        ],
      ],
    );
  }
}
