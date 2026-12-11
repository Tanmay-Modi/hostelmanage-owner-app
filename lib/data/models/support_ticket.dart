class SupportTicketReply {
  const SupportTicketReply({required this.author, required this.fromSuperAdmin, required this.message, required this.createdAt});

  factory SupportTicketReply.fromJson(Map<String, dynamic> json) => SupportTicketReply(
        author: json['author'] as String? ?? '',
        fromSuperAdmin: json['from_super_admin'] as bool? ?? false,
        message: json['message'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
      );

  final String author;
  final bool fromSuperAdmin;
  final String message;
  final String createdAt;
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.title,
    required this.priority,
    required this.status,
    this.description,
    this.replies = const [],
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      priority: json['priority'] as String? ?? '',
      status: json['status'] as String? ?? '',
      description: json['description'] as String?,
      replies: (json['replies'] as List?)?.map((e) => SupportTicketReply.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
    );
  }

  final String id;
  final String title;
  final String priority;
  final String status;
  final String? description;
  final List<SupportTicketReply> replies;
}
