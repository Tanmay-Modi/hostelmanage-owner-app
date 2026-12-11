class GalleryImage {
  const GalleryImage({
    required this.id,
    required this.imageUrl,
    required this.isCover,
    required this.sortOrder,
    this.caption,
  });

  factory GalleryImage.fromJson(Map<String, dynamic> json) {
    return GalleryImage(
      id: json['id'] as String,
      imageUrl: json['image_url'] as String? ?? '',
      isCover: json['is_cover'] as bool? ?? false,
      sortOrder: json['sort_order'] as int? ?? 0,
      caption: json['caption'] as String?,
    );
  }

  final String id;
  final String imageUrl;
  final bool isCover;
  final int sortOrder;
  final String? caption;
}
