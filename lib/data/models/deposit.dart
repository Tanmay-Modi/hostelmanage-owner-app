class Deposit {
  const Deposit({
    required this.id,
    required this.tenantName,
    required this.amount,
    required this.status,
    required this.collectedOn,
    required this.paymentMethod,
    this.tenantId,
    this.transactionId,
    this.deductions,
    this.refundableAmount,
    this.notes,
  });

  factory Deposit.fromJson(Map<String, dynamic> json) {
    return Deposit(
      id: json['id'] as String,
      tenantName: json['tenant_name'] as String? ?? '',
      tenantId: json['tenant_id'] as String?,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? '',
      collectedOn: json['collected_on'] as String? ?? '',
      paymentMethod: json['payment_method'] as String? ?? '',
      transactionId: json['transaction_id'] as String?,
      deductions: (json['deductions'] as num?)?.toDouble(),
      refundableAmount: (json['refundable_amount'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String tenantName;
  final String? tenantId;
  final double amount;
  final String status;
  final String collectedOn;
  final String paymentMethod;
  final String? transactionId;
  final double? deductions;
  final double? refundableAmount;
  final String? notes;
}
