class Floor {
  const Floor({
    required this.id,
    required this.floorNumber,
    required this.label,
    required this.description,
    required this.totalRooms,
    required this.roomCount,
    required this.amenityIds,
  });

  factory Floor.fromJson(Map<String, dynamic> json) {
    return Floor(
      id: json['id'] as String,
      floorNumber: (json['floorNumber'] as num?)?.toInt() ?? 0,
      label: json['label'] as String? ?? '',
      description: json['description'] as String?,
      totalRooms: (json['totalRooms'] as num?)?.toInt(),
      roomCount: (json['roomCount'] as num?)?.toInt() ?? 0,
      amenityIds: (json['amenityIds'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  final String id;
  final int floorNumber;
  final String label;
  final String? description;
  final int? totalRooms;
  final int roomCount;
  final List<String> amenityIds;
}
