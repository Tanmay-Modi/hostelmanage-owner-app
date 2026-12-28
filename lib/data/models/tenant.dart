class ActiveBooking {
  const ActiveBooking({required this.id, required this.roomNumber, required this.checkIn, required this.monthlyRent});

  factory ActiveBooking.fromJson(Map<String, dynamic> json) => ActiveBooking(
        id: json['id'] as String,
        roomNumber: json['room_number'] as String? ?? '',
        checkIn: json['check_in'] as String? ?? '',
        monthlyRent: (json['monthly_rent'] as num?)?.toDouble() ?? 0,
      );

  final String id;
  final String roomNumber;
  final String checkIn;
  final double monthlyRent;
}

class Tenant {
  const Tenant({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.isActive,
    required this.hasBooking,
    required this.kycStatus,
    required this.createdAt,
    this.activeBooking,
    this.stayStatus,
    bool? canAssignBed,
    this.propertyId,
    this.dateOfBirth,
    this.idProofType,
    this.idProofNumber,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.permanentAddress,
    this.signInLocked = false,
  }) : canAssignBed = canAssignBed ?? !hasBooking;

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      propertyId: (json['active_booking']?['property_id'] ?? json['property_id']) as String?,
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      hasBooking: json['has_booking'] as bool? ?? json['active_booking'] != null,
      stayStatus: json['stay_status'] as String?,
      canAssignBed: json['can_assign_bed'] as bool?,
      kycStatus: json['kyc_status'] as String? ?? 'not_submitted',
      createdAt: json['created_at'] as String? ?? '',
      activeBooking: json['active_booking'] != null
          ? ActiveBooking.fromJson(json['active_booking'] as Map<String, dynamic>)
          : null,
      dateOfBirth: json['date_of_birth'] as String?,
      idProofType: json['id_proof_type'] as String?,
      idProofNumber: json['id_proof_number'] as String?,
      emergencyContactName: json['emergency_contact_name'] as String?,
      emergencyContactPhone: json['emergency_contact_phone'] as String?,
      permanentAddress: json['permanent_address'] as String?,
      signInLocked: json['sign_in_locked'] as bool? ?? false,
    );
  }

  final String id;
  final String name;
  final String? propertyId;
  final String email;
  final String? phone;
  final bool isActive;
  final bool hasBooking;

  /// `active`, `unassigned` (added, no bed yet) or `checked_out`; null from
  /// older servers.
  final String? stayStatus;

  /// Has no bed or booking anywhere, so a free bed can be given to them.
  final bool canAssignBed;
  final String kycStatus;
  final String createdAt;
  final ActiveBooking? activeBooking;
  final String? dateOfBirth;
  final String? idProofType;
  final String? idProofNumber;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? permanentAddress;

  /// The tenant uses the tenant app, so only they can change the number and
  /// the email they sign in with.
  final bool signInLocked;
}
