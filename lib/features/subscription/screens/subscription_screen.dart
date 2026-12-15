import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_list_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/utils/error_message.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(subscriptionStatusProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: statusAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(friendlyErrorMessage(err, 'Failed to load subscription.'))),
        data: (status) {
          final plan = status.plan;
          return RefreshIndicator(
            onRefresh: () => ref.refresh(subscriptionStatusProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (plan == null)
                  const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No active subscription found.')))
                else
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(plan.planName ?? plan.plan, style: Theme.of(context).textTheme.titleLarge),
                              StatusChip(label: plan.status, color: statusColor(context, plan.status)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (plan.priceRupees != null)
                            Text('₹${plan.priceRupees!.toStringAsFixed(0)} / ${plan.billingPeriod ?? 'month'}'),
                          if (plan.startAt != null) Text('Started: ${plan.startAt}'),
                          if (plan.endAt != null) Text('Ends: ${plan.endAt}'),
                          if (plan.nextChargeAt != null) Text('Next charge: ${plan.nextChargeAt}'),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                Text('Payment History', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                if (status.payments.isEmpty)
                  const Padding(padding: EdgeInsets.all(16), child: Text('No payments recorded yet.'))
                else
                  ...status.payments.map((p) => AppListCard(
                        leading: const AppListIcon(icon: LucideIcons.crown),
                        title: '₹${p.amount.toStringAsFixed(0)}',
                        subtitle: p.paidAt ?? '—',
                        trailing: StatusChip(label: p.status, color: statusColor(context, p.status)),
                      )),
              ],
            ),
          );
        },
      ),
    );
  }
}
