class Staff {
  const Staff({
    required this.id,
    required this.fullName,
    required this.role,
    required this.monthlySalary,
    required this.joinedOn,
    required this.status,
    this.department,
    this.phone,
    this.email,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? '',
      role: json['role'] as String? ?? '',
      department: json['department'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      monthlySalary: (json['monthly_salary'] as num?)?.toDouble() ?? 0,
      joinedOn: json['joined_on'] as String? ?? '',
      status: json['status'] as String? ?? '',
    );
  }

  final String id;
  final String fullName;
  final String role;
  final String? department;
  final String? phone;
  final String? email;
  final double monthlySalary;
  final String joinedOn;
  final String status;
}
