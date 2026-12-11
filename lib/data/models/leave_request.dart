class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.name,
    required this.fromDate,
    required this.toDate,
    required this.totalDays,
    required this.reason,
    required this.status,
    this.approvedBy,
    this.rejectionReason,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json, {bool isTenant = false}) {
    return LeaveRequest(
      id: json['id'] as String,
      name: (isTenant ? json['tenant_name'] : json['staff_name']) as String? ?? '',
      fromDate: json['from_date'] as String? ?? '',
      toDate: json['to_date'] as String? ?? '',
      totalDays: (json['total_days'] as num?)?.toInt() ?? 0,
      reason: json['reason'] as String? ?? '',
      status: json['status'] as String? ?? '',
      approvedBy: json['approved_by'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
    );
  }

  final String id;
  final String name;
  final String fromDate;
  final String toDate;
  final int totalDays;
  final String reason;
  final String status;
  final String? approvedBy;
  final String? rejectionReason;
}
