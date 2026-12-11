/// The `pgUser` payload returned by `POST /api/pg/auth/otp/verify`.
class OwnerSession {
  const OwnerSession({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.roles,
  });

  factory OwnerSession.fromJson(Map<String, dynamic> json) {
    return OwnerSession(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      roles: (json['roles'] as List?)?.map((r) => r.toString()).toList() ?? const [],
    );
  }

  final String id;
  final String name;
  final String email;
  final String? phone;
  final List<String> roles;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'roles': roles,
      };
}
