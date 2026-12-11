class VisitorRequest {
  const VisitorRequest({
    required this.id,
    required this.tenantName,
    required this.visitorName,
    required this.visitorPhone,
    required this.relationship,
    required this.visitorCount,
    required this.purpose,
    required this.visitDate,
    required this.arrivalTime,
    required this.departureTime,
    required this.status,
    this.roomNumber,
    this.approvedBy,
    this.notes,
    this.remarks,
    this.passNumber,
  });

  factory VisitorRequest.fromJson(Map<String, dynamic> json) {
    return VisitorRequest(
      id: json['id'] as String,
      tenantName: json['tenant_name'] as String? ?? '',
      roomNumber: json['room_number'] as String?,
      visitorName: json['visitor_name'] as String? ?? '',
      visitorPhone: json['visitor_phone'] as String? ?? '',
      relationship: json['relationship'] as String? ?? '',
      visitorCount: (json['visitor_count'] as num?)?.toInt() ?? 1,
      purpose: json['purpose'] as String? ?? '',
      visitDate: json['visit_date'] as String? ?? '',
      arrivalTime: json['arrival_time'] as String? ?? '',
      departureTime: json['departure_time'] as String? ?? '',
      status: json['status'] as String? ?? '',
      approvedBy: json['approved_by'] as String?,
      notes: json['notes'] as String?,
      remarks: json['remarks'] as String?,
      passNumber: json['pass_number'] as String?,
    );
  }

  final String id;
  final String tenantName;
  final String? roomNumber;
  final String visitorName;
  final String visitorPhone;
  final String relationship;
  final int visitorCount;
  final String purpose;
  final String visitDate;
  final String arrivalTime;
  final String departureTime;
  final String status;
  final String? approvedBy;
  final String? notes;
  final String? remarks;
  final String? passNumber;
}
