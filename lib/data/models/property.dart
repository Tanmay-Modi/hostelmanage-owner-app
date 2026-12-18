class Property {
  const Property({
    required this.id,
    required this.name,
    required this.city,
    required this.state,
    required this.status,
    required this.totalRooms,
    required this.availableRooms,
    this.createdAt,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      status: json['status'] as String? ?? '',
      totalRooms: (json['total_rooms'] as num?)?.toInt() ?? 0,
      availableRooms: (json['available_rooms'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }

  final String id;
  final String name;
  final String city;
  final String state;
  final String status;
  final int totalRooms;
  final int availableRooms;
  final DateTime? createdAt;
}
