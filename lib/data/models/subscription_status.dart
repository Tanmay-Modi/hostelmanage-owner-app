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
