class Room {
  const Room({
    required this.id,
    required this.roomNumber,
    required this.type,
    required this.typeLabel,
    required this.capacity,
    required this.monthlyRent,
    required this.status,
    required this.propertyName,
    this.propertyId,
    this.floor,
    this.securityDeposit,
    this.amenities,
    this.description,
    this.isAc = false,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] as String,
      roomNumber: json['room_number'] as String? ?? '',
      type: json['type'] as String? ?? '',
      typeLabel: json['type_label'] as String? ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      monthlyRent: (json['monthly_rent'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? '',
      propertyName: json['property_name'] as String? ?? '',
      propertyId: json['property_id'] as String?,
      floor: json['floor'] as int?,
      securityDeposit: (json['security_deposit'] as num?)?.toDouble(),
      amenities: (json['amenities'] as List?)?.map((e) => e.toString()).toList(),
      description: json['description'] as String?,
      isAc: json['is_ac'] as bool? ?? false,
    );
  }

  final String id;
  final String roomNumber;
  final String type;
  final String typeLabel;
  final int capacity;
  final double monthlyRent;
  final String status;
  final String propertyName;
  final String? propertyId;
  final int? floor;
  final double? securityDeposit;
  final List<String>? amenities;
  final String? description;
  final bool isAc;
}
