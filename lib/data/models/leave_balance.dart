class LeaveBalance {
  const LeaveBalance({
    required this.id,
    required this.staffName,
    required this.leaveType,
    required this.leaveTypeCode,
    required this.year,
    required this.allocated,
    required this.used,
    required this.pending,
    required this.remaining,
  });

  factory LeaveBalance.fromJson(Map<String, dynamic> json) {
    return LeaveBalance(
      id: json['id'] as String,
      staffName: json['staff_name'] as String? ?? '',
      leaveType: json['leave_type'] as String? ?? '',
      leaveTypeCode: json['leave_type_code'] as String? ?? '',
      year: json['year'] as int? ?? 0,
      allocated: (json['allocated'] as num?)?.toDouble() ?? 0,
      used: (json['used'] as num?)?.toDouble() ?? 0,
      pending: (json['pending'] as num?)?.toDouble() ?? 0,
      remaining: (json['remaining'] as num?)?.toDouble() ?? 0,
    );
  }

  final String id;
  final String staffName;
  final String leaveType;
  final String leaveTypeCode;
  final int year;
  final double allocated;
  final double used;
  final double pending;
  final double remaining;
}
