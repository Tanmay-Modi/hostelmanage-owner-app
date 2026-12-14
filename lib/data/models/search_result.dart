class SearchItem {
  const SearchItem({required this.id, required this.label, required this.sublabel});

  factory SearchItem.fromJson(Map<String, dynamic> json) {
    return SearchItem(
      id: json['id'] as String,
      label: json['label'] as String? ?? '',
      sublabel: json['sublabel'] as String?,
    );
  }

  final String id;
  final String label;
  final String? sublabel;
}

class SearchGroup {
  const SearchGroup({required this.category, required this.items});

  factory SearchGroup.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List?) ?? const [];
    return SearchGroup(
      category: json['category'] as String? ?? '',
      items: items.map((e) => SearchItem.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  final String category;
  final List<SearchItem> items;
}
