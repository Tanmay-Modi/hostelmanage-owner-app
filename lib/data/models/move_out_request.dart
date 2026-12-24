class MoveOutRequest {
  const MoveOutRequest({
    required this.id,
    required this.tenantName,
    required this.roomNumber,
    required this.moveOutStatus,
    this.tenantId = '',
    this.requestedDate,
    this.requestedAt,
    this.reason,
    this.rejectionReason,
  });

  factory MoveOutRequest.fromJson(Map<String, dynamic> json) {
    return MoveOutRequest(
      id: json['id'] as String,
      tenantId: json['tenant_id'] as String? ?? '',
      tenantName: json['tenant_name'] as String? ?? '',
      roomNumber: json['room_number'] as String? ?? '',
      moveOutStatus: json['move_out_status'] as String? ?? '',
      requestedDate: json['requested_date'] as String?,
      requestedAt: json['requested_at'] as String?,
      reason: json['reason'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
    );
  }

  final String id;
  final String tenantId;
  final String tenantName;
  final String roomNumber;
  final String moveOutStatus;
  final String? requestedDate;
  final String? requestedAt;
  final String? reason;
  final String? rejectionReason;
}
