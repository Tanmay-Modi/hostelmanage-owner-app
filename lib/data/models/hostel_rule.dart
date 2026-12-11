class HostelRule {
  const HostelRule({
    required this.id,
    required this.title,
    required this.description,
    required this.displayOrder,
    required this.isActive,
  });

  factory HostelRule.fromJson(Map<String, dynamic> json) {
    return HostelRule(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  final String id;
  final String title;
  final String description;
  final int displayOrder;
  final bool isActive;
}
