import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/providers/auth_providers.dart';
import '../../../core/providers/property_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/property.dart';
import '../../../shared/utils/error_message.dart';
import '../../../shared/widgets/empty_state.dart';

/// Lets an owner with more than one property see all of them and switch
/// which one every property-scoped screen in the app is currently showing
/// (see `myFirstPropertyIdProvider` in `data_providers.dart`).
class HostelsScreen extends ConsumerWidget {
  const HostelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propertiesAsync = ref.watch(myPropertiesProvider);
    final activeId = ref.watch(activePropertyControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Hostels')),
      body: propertiesAsync.when(
        data: (properties) {
          if (properties.isEmpty) {
            return const EmptyState(icon: LucideIcons.building, message: 'No properties yet.');
          }

          final currentId = properties.any((p) => p.id == activeId) ? activeId : properties.first.id;

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myPropertiesProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: properties.length,
              itemBuilder: (context, index) => _HostelCard(
                property: properties[index],
                isCurrent: properties[index].id == currentId,
                onSwitch: () => ref.read(activePropertyControllerProvider.notifier).setActiveProperty(properties[index].id),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(friendlyErrorMessage(error, 'Could not load your properties.'))),
      ),
    );
  }
}

class _HostelCard extends StatelessWidget {
  const _HostelCard({required this.property, required this.isCurrent, required this.onSwitch});

  final Property property;
  final bool isCurrent;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final occupied = property.totalRooms - property.availableRooms;
    final rate = property.totalRooms == 0 ? 0 : ((occupied / property.totalRooms) * 100).round();
    final colors = context.colors;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: context.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(property.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                    const SizedBox(height: 2),
                    Text('${property.city}, ${property.state}', style: TextStyle(color: colors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: colors.primarySoft, borderRadius: BorderRadius.circular(AppRadius.pill)),
                  child: Text('Current', style: TextStyle(color: colors.primaryDark, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: _MiniStat(label: 'Rooms', value: '${property.totalRooms}')),
              Expanded(child: _MiniStat(label: 'Available', value: '${property.availableRooms}')),
              Expanded(child: _MiniStat(label: 'Occupancy', value: '$rate%')),
            ],
          ),
          if (!isCurrent) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(onPressed: onSwitch, child: const Text('Switch to this hostel')),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: kTabularNums.copyWith(fontSize: 16, fontWeight: FontWeight.w800)),
        Text(label, style: TextStyle(color: context.colors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
