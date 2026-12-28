class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.isRead,
    required this.createdAt,
    this.actionRoute,
    this.actionId,
    this.hostelId,
    this.hostelName,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      type: json['type'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      actionRoute: json['action_route'] as String?,
      actionId: json['action_id'] as String?,
      hostelId: json['hostel_id'] as String?,
      hostelName: json['hostel_name'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  final String id;
  final String type;
  final String title;
  final String description;
  final bool isRead;
  final String createdAt;

  /// The page of the website that this notification opens there.
  final String? actionRoute;
  final String? actionId;
  final String? hostelId;

  /// Which hostel it is about; only sent to an owner with more than one.
  final String? hostelName;
}
