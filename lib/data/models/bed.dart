class Bed {
  const Bed({required this.id, required this.bedCode, required this.roomNumber, required this.monthlyRent});

  factory Bed.fromJson(Map<String, dynamic> json) {
    return Bed(
      id: json['id'] as String,
      bedCode: json['bed_code'] as String? ?? '',
      roomNumber: json['room_number'] as String? ?? '',
      monthlyRent: (json['monthly_rent'] as num?)?.toDouble() ?? 0,
    );
  }

  final String id;
  final String bedCode;
  final String roomNumber;
  final double monthlyRent;
}
