class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime? readAt;
  final DateTime createdAt;
  final String? taskId;
  final String? healthRecordId;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    this.readAt,
    required this.createdAt,
    this.taskId,
    this.healthRecordId,
  });

  bool get isUnread => readAt == null;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? '',
      title: json['title'] ?? 'إشعار جديد',
      message: json['message'] ?? '',
      readAt: json['readAt'] != null ? DateTime.parse(json['readAt']) : null,
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      taskId: json['taskId'],
      healthRecordId: json['healthRecordId'],
    );
  }
}
