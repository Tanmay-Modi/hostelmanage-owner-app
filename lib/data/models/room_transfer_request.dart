class RoomTransferRequest {
  const RoomTransferRequest({
    required this.id,
    required this.tenantName,
    required this.currentRoomNumber,
    required this.status,
    required this.statusLabel,
    required this.createdAt,
    this.requestedRoomType,
    this.reason,
    this.approvedBedLabel,
    this.reviewedBy,
  });

  factory RoomTransferRequest.fromJson(Map<String, dynamic> json) {
    return RoomTransferRequest(
      id: json['id'] as String,
      tenantName: json['tenant_name'] as String? ?? '',
      currentRoomNumber: json['current_room_number'] as String? ?? '',
      requestedRoomType: json['requested_room_type'] as String?,
      reason: json['reason'] as String?,
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      approvedBedLabel: json['approved_bed_label'] as String?,
      reviewedBy: json['reviewed_by'] as String?,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  final String id;
  final String tenantName;
  final String currentRoomNumber;
  final String? requestedRoomType;
  final String? reason;
  final String status;
  final String statusLabel;
  final String? approvedBedLabel;
  final String? reviewedBy;
  final String createdAt;
}
