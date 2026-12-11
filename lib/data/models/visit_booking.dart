class VisitBooking {
  const VisitBooking({
    required this.id,
    required this.visitorName,
    required this.mobileNumber,
    required this.visitDate,
    required this.visitTime,
    required this.numberOfVisitors,
    required this.status,
    this.email,
    this.notes,
    this.remarks,
  });

  factory VisitBooking.fromJson(Map<String, dynamic> json) {
    return VisitBooking(
      id: json['id'] as String,
      visitorName: json['visitor_name'] as String? ?? '',
      mobileNumber: json['mobile_number'] as String? ?? '',
      visitDate: json['visit_date'] as String? ?? '',
      visitTime: json['visit_time'] as String? ?? '',
      numberOfVisitors: (json['number_of_visitors'] as num?)?.toInt() ?? 1,
      status: json['status'] as String? ?? '',
      email: json['email'] as String?,
      notes: json['notes'] as String?,
      remarks: json['remarks'] as String?,
    );
  }

  final String id;
  final String visitorName;
  final String mobileNumber;
  final String visitDate;
  final String visitTime;
  final int numberOfVisitors;
  final String status;
  final String? email;
  final String? notes;
  final String? remarks;
}
