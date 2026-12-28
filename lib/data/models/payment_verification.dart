class PaymentVerificationItem {
  const PaymentVerificationItem({
    required this.id,
    required this.tenantName,
    required this.roomNumber,
    required this.amount,
    required this.status,
    required this.statusLabel,
    required this.createdAt,
    this.paymentMethod,
    this.transactionId,
    this.screenshotPath,
    this.rejectionReason,
    this.reviewedBy,
    this.reviewedAt,
    this.canBeRefunded = false,
    this.referenceUsedBy,
  });

  factory PaymentVerificationItem.fromJson(Map<String, dynamic> json) {
    return PaymentVerificationItem(
      id: json['id'] as String,
      tenantName: json['tenant_name'] as String? ?? '',
      roomNumber: json['room_number'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      paymentMethod: json['payment_method'] as String?,
      transactionId: json['transaction_id'] as String?,
      screenshotPath: json['screenshot_path'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      reviewedBy: json['reviewed_by'] as String?,
      reviewedAt: json['reviewed_at'] as String?,
      canBeRefunded: json['can_be_refunded'] as bool? ?? false,
      referenceUsedBy: json['reference_used_by'] as String?,
    );
  }

  final String id;
  final String tenantName;
  final String roomNumber;
  final double amount;
  final String status;
  final String statusLabel;
  final String createdAt;
  final String? paymentMethod;
  final String? transactionId;
  final String? screenshotPath;
  final String? rejectionReason;
  final String? reviewedBy;
  final String? reviewedAt;

  /// Received for a booking that was cancelled, and not given back yet.
  final bool canBeRefunded;

  /// Another tenant already paid with the same reference.
  final String? referenceUsedBy;
}
