import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../invoices/screens/invoices_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../rooms/screens/rooms_screen.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider).session;
    final unreadAsync = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        children: [
          ListTile(
            title: Text(session?.name ?? ''),
            subtitle: Text(session?.email ?? ''),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.meeting_room_outlined),
            title: const Text('Rooms'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RoomsScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Invoices'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InvoicesScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications'),
            trailing: unreadAsync.maybeWhen(
              data: (count) => count > 0 ? CircleAvatar(radius: 10, child: Text('$count', style: const TextStyle(fontSize: 11))) : null,
              orElse: () => null,
            ),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const NotificationsScreen()))
                .then((_) => ref.invalidate(unreadNotificationCountProvider)),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Log out', style: TextStyle(color: Colors.red)),
            onTap: () => ref.read(sessionControllerProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}
