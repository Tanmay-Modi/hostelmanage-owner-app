class FoodMenuItem {
  const FoodMenuItem({
    required this.id,
    required this.itemName,
    required this.mealType,
    required this.isVeg,
    required this.daysOfWeek,
    required this.status,
    this.allergens,
    this.description,
  });

  factory FoodMenuItem.fromJson(Map<String, dynamic> json) {
    return FoodMenuItem(
      id: json['id'] as String,
      itemName: json['item_name'] as String? ?? '',
      mealType: json['meal_type'] as String? ?? '',
      isVeg: json['is_veg'] as bool? ?? true,
      daysOfWeek: (json['days_of_week'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      status: json['status'] as String? ?? '',
      allergens: json['allergens'] as String?,
      description: json['description'] as String?,
    );
  }

  final String id;
  final String itemName;
  final String mealType;
  final bool isVeg;
  final List<String> daysOfWeek;
  final String status;
  final String? allergens;
  final String? description;
}
