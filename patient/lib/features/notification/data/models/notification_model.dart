class NotificationModel {
  final String id;
  final String userId;
  final String organizationId;
  final String type;
  final String title;
  final String description;
  final Map<String, dynamic>? metadata;
  final bool isRead;
  final String createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final String? emailMessageId;
  final String? deliveryStatus;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.organizationId,
    required this.type,
    required this.title,
    required this.description,
    this.metadata,
    required this.isRead,
    required this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.emailMessageId,
    this.deliveryStatus,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      organizationId: json['organization_id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      metadata: json['metadata'] as Map<String, dynamic>?,
      isRead: json['is_read'] ?? false,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at']?.toString(),
      deletedAt: json['deleted_at']?.toString(),
      emailMessageId: json['email_message_id']?.toString(),
      deliveryStatus: json['delivery_status']?.toString(),
    );
  }
}
