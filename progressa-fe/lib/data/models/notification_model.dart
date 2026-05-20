class NotificationModel {
  final String id;
  final String type;
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.type,
    required this.data,
    this.readAt,
    required this.createdAt,
  });

  bool get isRead => readAt != null;

  String get title {
    final titleData = data['title'];
    if (titleData is Map) {
      // Logic for resolving bilingual titles will be handled in UI or here
      return titleData
          .toString(); // Placeholder, resolveBilingual will be used in UI
    }
    return titleData?.toString() ?? '';
  }

  String get message {
    final messageData = data['message'];
    if (messageData is Map) {
      return messageData.toString(); // Placeholder
    }
    return messageData?.toString() ?? '';
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      type: json['type'],
      data: json['data'] is Map ? json['data'] : {},
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
