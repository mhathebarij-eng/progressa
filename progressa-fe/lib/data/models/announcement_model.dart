class AnnouncementModel {
  final int id;
  final dynamic title; // Can be String or Map<String, dynamic>
  final dynamic body; // Can be String or Map<String, dynamic>
  final String? type;
  final String? priority;
  final DateTime createdAt;
  final String? authorName;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.body,
    this.type,
    this.priority,
    required this.createdAt,
    this.authorName,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] is String ? int.parse(json['id']) : (json['id'] ?? 0),
      title: json['title'],
      body: json['body'],
      type: json['type']?.toString(),
      priority: json['priority']?.toString(),
      createdAt: DateTime.parse(json['created_at']),
      authorName: json['author'] is Map
          ? json['author']['name']?.toString()
          : null,
    );
  }
}
