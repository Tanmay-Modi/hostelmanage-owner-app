class Payment {
  const Payment({
    required this.id,
    this.tenantId,
    required this.tenantName,
    required this.roomNumber,
    required this.amount,
    required this.dueDate,
    required this.paidAt,
    required this.status,
    required this.statusLabel,
    required this.paymentMethod,
    required this.billingPeriod,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      tenantId: json['tenant_id'] as String?,
      tenantName: json['tenant_name'] as String? ?? '',
      roomNumber: json['room_number'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      dueDate: json['due_date'] as String? ?? '',
      paidAt: json['paid_at'] as String?,
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      paymentMethod: json['payment_method'] as String?,
      billingPeriod: json['billing_period'] as String?,
    );
  }

  final String id;
  final String? tenantId;
  final String tenantName;
  final String roomNumber;
  final double amount;
  final String dueDate;
  final String? paidAt;
  final String status;
  final String statusLabel;
  final String? paymentMethod;
  final String? billingPeriod;
}
