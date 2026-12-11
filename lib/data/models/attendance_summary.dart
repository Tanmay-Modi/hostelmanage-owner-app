class AttendanceSummaryRow {
  const AttendanceSummaryRow({
    required this.staffId,
    required this.staffName,
    required this.present,
    required this.absent,
    required this.late,
    required this.leave,
  });

  factory AttendanceSummaryRow.fromJson(Map<String, dynamic> json) {
    return AttendanceSummaryRow(
      staffId: json['staff_id'] as String,
      staffName: json['staff_name'] as String? ?? '',
      present: json['present'] as int? ?? 0,
      absent: json['absent'] as int? ?? 0,
      late: json['late'] as int? ?? 0,
      leave: json['leave'] as int? ?? 0,
    );
  }

  final String staffId;
  final String staffName;
  final int present;
  final int absent;
  final int late;
  final int leave;
}
