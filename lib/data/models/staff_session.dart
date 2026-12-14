/// The Staff member currently signed in to Staff mode — a separate login
/// mode from the owner's own session (see StaffSessionController), since a
/// Staff entity isn't a PgUser and has its own phone+OTP auth
/// (StaffPortal\Controller\AuthController) and its own JWT.
class StaffSession {
  const StaffSession({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.phone,
    required this.propertyId,
  });

  factory StaffSession.fromJson(Map<String, dynamic> json) {
    return StaffSession(
      id: json['id'] as String,
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      role: json['role'] as String? ?? '',
      phone: json['phone'] as String?,
      propertyId: json['property_id'] as String,
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final String role;
  final String? phone;
  final String propertyId;

  String get fullName => '$firstName $lastName'.trim();

  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'role': role,
        'phone': phone,
        'property_id': propertyId,
      };
}
