/// What is recorded for one staff member on one day.
class AttendanceRecord {
  const AttendanceRecord({required this.id, required this.staffId, required this.staffName, required this.date, required this.status, this.notes});

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as String,
      staffId: json['staff_id'] as String? ?? '',
      staffName: json['staff_name'] as String? ?? '',
      date: json['date'] as String? ?? '',
      status: json['status'] as String? ?? '',
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String staffId;
  final String staffName;
  final String date;
  final String status;
  final String? notes;
}
