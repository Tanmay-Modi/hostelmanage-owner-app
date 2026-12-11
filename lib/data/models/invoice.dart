class Invoice {
  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.tenantName,
    required this.amount,
    required this.status,
    required this.statusLabel,
    required this.dueDate,
    required this.issuedAt,
    required this.isOverdue,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'] as String,
      invoiceNumber: json['invoice_number'] as String? ?? '',
      tenantName: json['tenant_name'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      dueDate: json['due_date'] as String? ?? '',
      issuedAt: json['issued_at'] as String? ?? '',
      isOverdue: json['is_overdue'] as bool? ?? false,
    );
  }

  final String id;
  final String invoiceNumber;
  final String tenantName;
  final double amount;
  final String status;
  final String statusLabel;
  final String dueDate;
  final String issuedAt;
  final bool isOverdue;
}
