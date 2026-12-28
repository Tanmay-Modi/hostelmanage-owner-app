class KycSlot {
  const KycSlot({
    this.documentNumber,
    this.status,
    this.issuedBy,
    this.notes,
  });

  factory KycSlot.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const KycSlot();
    return KycSlot(
      documentNumber: json['document_number'] as String?,
      status: json['status'] as String?,
      issuedBy: json['issued_by'] as String?,
      notes: json['notes'] as String?,
    );
  }

  final String? documentNumber;
  final String? status;
  final String? issuedBy;
  final String? notes;

  bool get isSubmitted => documentNumber != null;
}

class KycDocument {
  const KycDocument({
    required this.id,
    required this.tenantName,
    required this.overallStatus,
    this.tenantId,
    this.slots = const {},
  });

  factory KycDocument.fromJson(Map<String, dynamic> json) {
    final rawSlots = (json['slots'] as Map<String, dynamic>?) ?? {};
    return KycDocument(
      id: json['id'] as String,
      tenantId: json['tenant_id'] as String?,
      tenantName: json['tenant_name'] as String? ?? '',
      overallStatus: json['overall_status'] as String? ?? 'not_submitted',
      slots: rawSlots.map((key, value) => MapEntry(key, KycSlot.fromJson(value as Map<String, dynamic>?))),
    );
  }

  final String id;

  /// Null only from an older server.
  final String? tenantId;
  final String tenantName;
  final String overallStatus;
  final Map<String, KycSlot> slots;
}
