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
    this.bedCode,
    this.holdUntil,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      roomNumber: json['room_number'] as String? ?? '',
      tenantName: json['tenant_name'] as String? ?? '',
      tenantEmail: json['tenant_email'] as String? ?? '',
      checkIn: json['check_in'] as String? ?? '',
      checkOut: json['check_out'] as String?,
      bedCode: json['bed_code'] as String?,
      holdUntil: json['hold_until'] as String?,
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
  final String? bedCode;

  /// The bed is kept until then for an approved request that is not paid yet.
  final String? holdUntil;

  /// Not a stay yet: it waits for the owner, for the tenant's payment, or for
  /// the owner to check that payment.
  bool get isRequest => const {'pending', 'pending_approval', 'approved', 'payment_submitted'}.contains(status);
  bool get canApprove => status == 'pending';
  bool get canReject => status == 'pending' || status == 'approved';
}
