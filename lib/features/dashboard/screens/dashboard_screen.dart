import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/auth_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider).session;
    final propertiesAsync = ref.watch(myPropertiesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myPropertiesProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Welcome, ${session?.name ?? ''}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            propertiesAsync.when(
              data: (properties) {
                if (properties.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: Text('No properties found for your account yet.')),
                  );
                }
                return Column(
                  children: properties
                      .map((p) => Card(
                            child: ListTile(
                              title: Text(p.name),
                              subtitle: Text('${p.city}, ${p.state}'),
                              trailing: Text('${p.availableRooms}/${p.totalRooms} available'),
                            ),
                          ))
                      .toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(child: Text('Could not load properties: $error')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
