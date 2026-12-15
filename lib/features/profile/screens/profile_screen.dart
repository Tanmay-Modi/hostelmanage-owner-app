import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../settings/screens/settings_screen.dart';
import 'edit_profile_screen.dart';
import '../../../shared/utils/error_message.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(ownerProfileProvider);
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          profileAsync.maybeWhen(
            data: (profile) => IconButton(
              icon: const Icon(LucideIcons.pencil),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => EditProfileScreen(profile: profile)))
                  .then((_) => ref.invalidate(ownerProfileProvider)),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          IconButton(
            icon: Icon(LucideIcons.log_out, color: colors.danger),
            tooltip: 'Log out',
            onPressed: () => ref.read(sessionControllerProvider.notifier).logout(),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CircleAvatar(
                radius: 32,
                child: Text(profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?', style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(height: 12),
              Text(profile.name, style: Theme.of(context).textTheme.titleLarge),
              Text(profile.email, style: TextStyle(color: colors.textSecondary)),
              if (profile.phone != null) Text(profile.phone!, style: TextStyle(color: colors.textSecondary)),
              const SizedBox(height: 24),
              if (profile.property != null) ...[
                Text('Property', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.property!.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        if (profile.property!.address != null) Text(profile.property!.address!),
                        if (profile.property!.city != null)
                          Text('${profile.property!.city}, ${profile.property!.state ?? ''} ${profile.property!.pincode ?? ''}'),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(LucideIcons.settings),
                  title: const Text('Settings'),
                  subtitle: const Text('GST, bank, payments, email, SMS, WhatsApp'),
                  trailing: const Icon(LucideIcons.chevron_right),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load profile.'))),
      ),
    );
  }
}
