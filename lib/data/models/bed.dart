class Bed {
  const Bed({
    required this.id,
    required this.bedCode,
    required this.roomNumber,
    required this.monthlyRent,
    this.roomId,
    this.status,
    this.notes,
    this.activeTenantName,
    this.activeBookingId,
    this.activeTenantId,
  });

  factory Bed.fromJson(Map<String, dynamic> json) {
    return Bed(
      id: json['id'] as String,
      bedCode: json['bed_code'] as String? ?? '',
      roomId: json['room_id'] as String?,
      roomNumber: json['room_number'] as String? ?? '',
      monthlyRent: (json['monthly_rent'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String?,
      notes: json['notes'] as String?,
      activeTenantName: json['active_tenant_name'] as String?,
      activeBookingId: json['active_booking_id'] as String?,
      activeTenantId: json['active_tenant_id'] as String?,
    );
  }

  final String id;
  final String bedCode;
  final String? roomId;
  final String roomNumber;
  final double monthlyRent;
  final String? status;
  final String? notes;
  final String? activeTenantName;

  /// Only when one bed is loaded, not in lists.
  final String? activeBookingId;
  final String? activeTenantId;
}
