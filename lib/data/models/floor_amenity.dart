class FloorAmenity {
  const FloorAmenity({required this.id, required this.name, required this.icon});

  factory FloorAmenity.fromJson(Map<String, dynamic> json) {
    return FloorAmenity(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String? ?? '🏢',
    );
  }

  final String id;
  final String name;
  final String icon;
}
