class Booking {
  const Booking({
    required this.id,
    required this.roomNumber,
    required this.tenantName,
    required this.tenantEmail,
    required this.checkIn,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.status,
    required this.totalPaid,
    required this.createdAt,
    this.checkOut,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      roomNumber: json['room_number'] as String? ?? '',
      tenantName: json['tenant_name'] as String? ?? '',
      tenantEmail: json['tenant_email'] as String? ?? '',
      checkIn: json['check_in'] as String? ?? '',
      checkOut: json['check_out'] as String?,
      monthlyRent: (json['monthly_rent'] as num?)?.toDouble() ?? 0,
      securityDeposit: (json['security_deposit'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? '',
      totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  final String id;
  final String roomNumber;
  final String tenantName;
  final String tenantEmail;
  final String checkIn;
  final String? checkOut;
  final double monthlyRent;
  final double securityDeposit;
  final String status;
  final double totalPaid;
  final String createdAt;
}
