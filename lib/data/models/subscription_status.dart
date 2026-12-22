class SubscriptionPlanInfo {
  const SubscriptionPlanInfo({
    required this.plan,
    required this.status,
    this.planName,
    this.priceRupees,
    this.billingPeriod,
    this.startAt,
    this.endAt,
    this.nextChargeAt,
    this.isFreeTrial = false,
    this.trialEndsAt,
    this.trialEndKnown = false,
  });

  factory SubscriptionPlanInfo.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanInfo(
      plan: json['plan'] as String? ?? '',
      status: json['status'] as String? ?? '',
      planName: json['plan_name'] as String?,
      priceRupees: (json['price_rupees'] as num?)?.toDouble(),
      billingPeriod: json['billing_period'] as String?,
      startAt: json['start_at'] as String?,
      endAt: json['end_at'] as String?,
      nextChargeAt: json['next_charge_at'] as String?,
      // Older servers don't send is_free_trial / trial_ends_at: a ₹0 plan is
      // then treated as a trial whose end date is unknown.
      isFreeTrial: json['is_free_trial'] as bool? ?? ((json['price_rupees'] as num?) == 0),
      trialEndsAt: json['trial_ends_at'] as String?,
      trialEndKnown: json.containsKey('trial_ends_at'),
    );
  }

  final String plan;
  final String status;
  final String? planName;
  final double? priceRupees;
  final String? billingPeriod;
  final String? startAt;
  final String? endAt;
  final String? nextChargeAt;

  /// A free trial ends on [trialEndsAt], not [endAt]/[nextChargeAt] (those
  /// are one billing cycle the server sets for every plan) and never charges.
  final bool isFreeTrial;
  final String? trialEndsAt;

  /// The server sent `trial_ends_at`, so a null [trialEndsAt] on a free
  /// trial really means "no end date" (demo/QA accounts), not "unknown".
  final bool trialEndKnown;
}

class SubscriptionPaymentEntry {
  const SubscriptionPaymentEntry({required this.id, required this.amount, required this.status, this.paidAt});

  factory SubscriptionPaymentEntry.fromJson(Map<String, dynamic> json) {
    return SubscriptionPaymentEntry(
      id: json['id'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? '',
      paidAt: json['paid_at'] as String?,
    );
  }

  final String id;
  final double amount;
  final String status;
  final String? paidAt;
}

class SubscriptionStatus {
  const SubscriptionStatus({this.plan, required this.payments});

  factory SubscriptionStatus.fromJson(Map<String, dynamic> json) {
    final planJson = json['subscription'] as Map<String, dynamic>?;
    final paymentsJson = (json['payments'] as List?) ?? const [];
    return SubscriptionStatus(
      plan: planJson != null ? SubscriptionPlanInfo.fromJson(planJson) : null,
      payments: paymentsJson.map((e) => SubscriptionPaymentEntry.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  final SubscriptionPlanInfo? plan;
  final List<SubscriptionPaymentEntry> payments;
}
