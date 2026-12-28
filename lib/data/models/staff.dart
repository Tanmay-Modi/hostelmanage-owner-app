class Staff {
  const Staff({
    required this.id,
    required this.fullName,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.monthlySalary,
    required this.joinedOn,
    required this.status,
    this.department,
    this.phone,
    this.email,
    this.appAccess = true,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    final fullName = json['full_name'] as String? ?? '';
    return Staff(
      id: json['id'] as String,
      fullName: fullName,
      firstName: json['first_name'] as String? ?? fullName.split(' ').first,
      lastName: json['last_name'] as String? ?? fullName.split(' ').skip(1).join(' '),
      role: json['role'] as String? ?? '',
      department: json['department'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      monthlySalary: (json['monthly_salary'] as num?)?.toDouble() ?? 0,
      joinedOn: json['joined_on'] as String? ?? '',
      appAccess: json['app_access'] as bool? ?? true,
      status: json['status'] as String? ?? '',
    );
  }

  final String id;
  final String fullName;
  final String firstName;
  final String lastName;
  final String role;
  final String? department;
  final String? phone;
  final String? email;
  final double monthlySalary;
  final String joinedOn;
  final String status;

  /// May sign in to the staff app.
  final bool appAccess;
}
