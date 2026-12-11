class GatePassHistoryEntry {
  const GatePassHistoryEntry({required this.status, required this.remark, required this.performedBy, required this.createdAt});

  factory GatePassHistoryEntry.fromJson(Map<String, dynamic> json) => GatePassHistoryEntry(
        status: json['status'] as String? ?? '',
        remark: json['remark'] as String?,
        performedBy: json['performed_by'] as String?,
        createdAt: json['created_at'] as String? ?? '',
      );

  final String status;
  final String? remark;
  final String? performedBy;
  final String createdAt;
}

class GatePass {
  const GatePass({
    required this.id,
    required this.tenantName,
    required this.roomNumber,
    required this.type,
    required this.typeLabel,
    required this.status,
    required this.statusLabel,
    required this.exitDate,
    required this.exitTime,
    required this.isLate,
    required this.createdAt,
    this.reason,
    this.phoneNumber,
    this.expectedReturnDate,
    this.expectedReturnTime,
    this.notes,
    this.remarks,
    this.qrDataUri,
    this.history = const [],
  });

  factory GatePass.fromJson(Map<String, dynamic> json) {
    return GatePass(
      id: json['id'] as String,
      tenantName: json['tenant_name'] as String? ?? '',
      roomNumber: json['room_number'] as String? ?? '',
      type: json['type'] as String? ?? '',
      typeLabel: json['type_label'] as String? ?? '',
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      exitDate: json['exit_date'] as String? ?? '',
      exitTime: json['exit_time'] as String? ?? '',
      isLate: json['is_late'] as bool? ?? false,
      createdAt: json['created_at'] as String? ?? '',
      reason: json['reason'] as String?,
      phoneNumber: json['phone_number'] as String?,
      expectedReturnDate: json['expected_return_date'] as String?,
      expectedReturnTime: json['expected_return_time'] as String?,
      notes: json['notes'] as String?,
      remarks: json['remarks'] as String?,
      qrDataUri: json['qr_data_uri'] as String?,
      history: (json['history'] as List?)
              ?.map((e) => GatePassHistoryEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  final String id;
  final String tenantName;
  final String roomNumber;
  final String type;
  final String typeLabel;
  final String status;
  final String statusLabel;
  final String exitDate;
  final String exitTime;
  final bool isLate;
  final String createdAt;
  final String? reason;
  final String? phoneNumber;
  final String? expectedReturnDate;
  final String? expectedReturnTime;
  final String? notes;
  final String? remarks;
  final String? qrDataUri;
  final List<GatePassHistoryEntry> history;
}
