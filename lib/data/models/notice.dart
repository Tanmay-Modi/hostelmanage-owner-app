class Notice {
  const Notice({
    required this.id,
    required this.title,
    required this.type,
    required this.priority,
    required this.status,
    required this.isExpired,
    this.content,
    this.audience,
    this.floor,
    this.postedBy,
    this.expiryDate,
  });

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? '',
      priority: json['priority'] as String? ?? '',
      status: json['status'] as String? ?? '',
      isExpired: json['is_expired'] as bool? ?? false,
      content: json['content'] as String?,
      audience: json['audience'] as String?,
      floor: (json['floor'] as num?)?.toInt(),
      postedBy: json['posted_by'] as String?,
      expiryDate: json['expiry_date'] as String?,
    );
  }

  final String id;
  final String title;
  final String type;
  final String priority;
  final String status;
  final bool isExpired;
  final String? content;
  final String? audience;
  final int? floor;
  final String? postedBy;
  final String? expiryDate;
}
