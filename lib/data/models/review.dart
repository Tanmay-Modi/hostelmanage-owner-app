class Review {
  const Review({
    required this.id,
    required this.tenantName,
    required this.rating,
    required this.comment,
    required this.status,
    this.title,
    this.adminReply,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      tenantName: json['tenant_name'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      comment: json['comment'] as String? ?? '',
      status: json['status'] as String? ?? '',
      title: json['title'] as String?,
      adminReply: json['admin_reply'] as String?,
    );
  }

  final String id;
  final String tenantName;
  final double rating;
  final String comment;
  final String status;
  final String? title;
  final String? adminReply;
}
