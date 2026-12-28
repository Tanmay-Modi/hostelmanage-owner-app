class ComplaintReply {
  const ComplaintReply({required this.author, required this.fromOwner, required this.message, required this.createdAt});

  factory ComplaintReply.fromJson(Map<String, dynamic> json) => ComplaintReply(
        author: json['author'] as String? ?? '',
        fromOwner: json['from_owner'] as bool? ?? false,
        message: json['message'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
      );

  final String author;
  final bool fromOwner;
  final String message;
  final String createdAt;
}

class Complaint {
  const Complaint({
    required this.id,
    required this.tenantName,
    required this.subject,
    required this.category,
    required this.status,
    required this.statusLabel,
    required this.createdAt,
    this.description,
    this.resolution,
    this.resolvedAt,
    this.replies = const [],
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'] as String,
      tenantName: json['tenant_name'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      category: json['category'] as String? ?? '',
      status: json['status'] as String? ?? '',
      statusLabel: json['status_label'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      description: json['description'] as String?,
      resolution: json['resolution'] as String?,
      resolvedAt: json['resolved_at'] as String?,
      replies: (json['replies'] as List?)?.map((e) => ComplaintReply.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
    );
  }

  final String id;
  final String tenantName;
  final String subject;
  final String category;
  final String status;
  final String statusLabel;
  final String createdAt;
  final String? description;
  final String? resolution;
  final String? resolvedAt;
  final List<ComplaintReply> replies;

  bool get isOpen => status == 'open' || status == 'in_progress';
}
