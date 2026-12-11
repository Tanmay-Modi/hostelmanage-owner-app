import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../complaints/screens/complaints_screen.dart';
import '../../invoices/screens/invoices_screen.dart';
import '../../kyc/screens/kyc_screen.dart';
import '../../move_out/screens/move_outs_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../rooms/screens/rooms_screen.dart';
import '../../visitor_requests/screens/visitor_requests_screen.dart';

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
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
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
          ListTile(
            leading: const Icon(Icons.report_problem_outlined),
            title: const Text('Complaints'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ComplaintsScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: const Text('KYC Documents'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const KycScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.logout_outlined),
            title: const Text('Move-Out Requests'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MoveOutsScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.how_to_reg_outlined),
            title: const Text('Visitor Requests'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VisitorRequestsScreen())),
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
