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
}
