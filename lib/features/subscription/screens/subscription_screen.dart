import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/data_providers.dart';
import '../../../data/models/subscription_status.dart';
import '../../../shared/ui/ui.dart';
import '../../../core/l10n/l10n.dart';

/// Current plan, where the billing period stands, and billing history.
/// Read-only: the app has no checkout, so it shows no upgrade buttons.
class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(subscriptionStatusProvider);
    final status = async.valueOrNull;

    final List<Widget> body;
    if (async.isLoading && status == null) {
      body = const [Skeleton(height: 230, radius: 30), SizedBox(height: 22), SkeletonList(rows: 3, header: false)];
    } else if (async.hasError && status == null) {
      body = [ErrorCard(what: 'your plan', onRetry: () => ref.invalidate(subscriptionStatusProvider))];
    } else {
      final plan = status!.plan;
      body = [
        if (plan == null)
          EmptyCard(
            kind: 'sparkle',
            title: tr('No active plan'),
            message: tr('Your plan and renewal dates will show here once your Hostel Manage subscription is active.'),
          )
        else ...[
          _PlanHero(plan: plan),
          SectionHeader(tr('Plan details')),
          HmCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: KvList([
              (tr('Plan'), plan.planName ?? _title(plan.plan)),
              if (plan.priceRupees != null) (tr('Price'), '${inr(plan.priceRupees!)} / ${_period(plan.billingPeriod)}'),
              if (plan.startAt != null) (tr('Started on'), dstr(plan.startAt, year: true)),
              // A free trial never charges and ends on trial_ends_at, so the
              // billing-cycle dates (end_at / next_charge_at) don't apply.
              if (plan.isFreeTrial) ...[
                if (plan.trialEndsAt != null)
                  (tr('Trial ends'), dstr(plan.trialEndsAt, year: true))
                else if (plan.trialEndKnown)
                  (tr('Trial ends'), tr('No end date')),
              ] else ...[
                if (plan.endAt != null) (tr('Current period ends'), dstr(plan.endAt, year: true)),
                if (plan.nextChargeAt != null) (tr('Next charge'), dstr(plan.nextChargeAt, year: true)),
              ],
            ]),
          ),
        ],
        SectionHeader(tr('Billing history'), trailing: status.payments.isEmpty ? null : Text(plural(status.payments.length, 'payment'), style: T.small(context, color: context.c.text2, w: 600))),
        if (status.payments.isEmpty)
          EmptyCard(kind: 'pay', title: tr('No payments yet'), message: tr('Your subscription payments and receipts will be listed here.'))
        else
          HmList(children: [for (final p in status.payments) _PaymentRow(p)]),
      ];
    }

    return HmScreen(
      title: tr('Subscription'),
      hideTabBar: true,
      subtitle: status?.plan == null ? null : Text(tr('Your Hostel Manage plan')),
      onRefresh: () async {
        ref.invalidate(subscriptionStatusProvider);
        await ref.read(subscriptionStatusProvider.future);
      },
      children: body,
    );
  }
}

String _title(String s) => s.isEmpty ? '—' : s[0].toUpperCase() + s.substring(1).replaceAll('_', ' ');

String _period(String? p) => switch (p) {
      'monthly' || 'month' || null => 'month',
      'yearly' || 'annual' || 'year' => 'year',
      'quarterly' => 'quarter',
      final other => other,
    };

/// Badge text and tone for a subscription status, with "Renews soon" (or
/// "Trial ends soon") when an active plan is in its last week.
(String, Tone, String) _statusLook(String status, int? daysLeft, {bool trial = false}) => switch (status) {
      'active' when daysLeft != null && daysLeft <= 7 => (trial ? tr('Trial ends soon') : tr('Renews soon'), Tone.amber, 'clock'),
      'active' => (tr('Active'), Tone.green, 'check'),
      'created' || 'authenticated' || 'pending' => (tr('Pending'), Tone.amber, 'clock'),
      'halted' || 'suspended' => (tr('Payment issue'), Tone.red, 'alert'),
      'expired' => (tr('Expired'), Tone.red, 'alert'),
      'cancelled' => (tr('Cancelled'), Tone.slate, 'x'),
      'completed' => (tr('Completed'), Tone.slate, 'check'),
      _ => (_title(status), Tone.slate, 'info'),
    };

class _PlanHero extends StatelessWidget {
  const _PlanHero({required this.plan});
  final SubscriptionPlanInfo plan;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final start = parseDate(plan.startAt);
    final trial = plan.isFreeTrial;
    // A free trial runs until trial_ends_at (null = no end date, or unknown on
    // older servers); the billing-cycle dates are only for paid plans.
    final end = trial ? parseDate(plan.trialEndsAt) : (parseDate(plan.endAt) ?? parseDate(plan.nextChargeAt));
    final today = DateUtils.dateOnly(DateTime.now());
    final daysLeft = end?.difference(today).inDays;
    final total = (start != null && end != null) ? end.difference(start).inDays : null;
    final used = (total != null && total > 0) ? (today.difference(start!).inDays / total).clamp(0.0, 1.0) : null;
    final look = _statusLook(plan.status, daysLeft, trial: trial);
    final ended = daysLeft != null && daysLeft < 0;

    return HeroCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          HmTile(icon: 'sparkle', tone: Tone.amber, size: 40, bg: c.card),
          const SizedBox(width: 10),
          Expanded(child: Text(tr('Current plan'), style: hmText(14, w: 650, color: c.text2))),
          HmBadge(look.$1, tone: look.$2, icon: look.$3, height: 26, bg: c.card),
        ]),
        const SizedBox(height: 16),
        Text(plan.planName ?? _title(plan.plan), style: T.largeTitle(context), maxLines: 1, overflow: TextOverflow.ellipsis),
        if (plan.priceRupees != null) ...[
          const SizedBox(height: 4),
          Text.rich(TextSpan(children: [
            TextSpan(text: inr(plan.priceRupees!), style: T.moneyL(context)),
            TextSpan(text: '  / ${_period(plan.billingPeriod)}', style: hmText(14, color: c.text2)),
          ])),
        ],
        if (used != null && end != null) ...[
          const SizedBox(height: 18),
          ProgressBar(value: ended ? 1 : used, color: look.$2 == Tone.green ? c.primary : look.$2.fg(c), track: c.heroStat),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text(start == null ? '' : dfmt(start), style: T.xs(context, color: c.text2))),
            Text(dfmt(end, year: end.year != today.year), style: T.xs(context, color: c.text2)),
          ]),
        ],
        if (daysLeft != null) ...[
          const SizedBox(height: 14),
          HeroStat(
            child: Row(children: [
              HmIcon(ended ? 'alert' : 'calendar', size: 18, color: ended ? c.danger : c.text),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ended
                      ? tr('Ended {0} ago', [plural(-daysLeft, 'day')])
                      : daysLeft == 0
                          ? tr('Ends today')
                          : tr('{0} left in {1}', [plural(daysLeft, 'day'), trial ? tr('your trial') : tr('this period')]),
                  style: hmText(14, w: 650, color: ended ? c.danger : c.text),
                ),
              ),
              if (!ended && !trial && plan.nextChargeAt != null) Text(tr('Renews {0}', [dstr(plan.nextChargeAt)]), style: T.xs(context, color: c.text2, w: 600)),
            ]),
          ),
        ] else if (trial && plan.trialEndKnown) ...[
          const SizedBox(height: 14),
          HeroStat(
            child: Row(children: [
              HmIcon('calendar', size: 18, color: c.text),
              const SizedBox(width: 10),
              Expanded(child: Text(tr('Free trial with no end date'), style: hmText(14, w: 650, color: c.text))),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow(this.p);
  final SubscriptionPaymentEntry p;

  @override
  Widget build(BuildContext context) {
    final paid = p.status == 'paid';
    final failed = p.status == 'failed';
    final when = parseDateTime(p.paidAt?.split(' ').first, p.paidAt?.split(' ').elementAtOrNull(1));
    return HmListItem(
      leading: HmTile(icon: failed ? 'xCircle' : 'receipt', tone: failed ? Tone.red : (paid ? Tone.green : Tone.amber)),
      title: inr(p.amount),
      subtitle: when != null ? dtfmt(when) : (failed ? tr('Payment did not go through') : tr('Awaiting confirmation')),
      trailing: HmBadge(
        paid ? tr('Paid') : (failed ? tr('Failed') : _title(p.status)),
        tone: paid ? Tone.green : (failed ? Tone.red : Tone.amber),
        icon: paid ? 'check' : (failed ? 'x' : 'clock'),
      ),
    );
  }
}
