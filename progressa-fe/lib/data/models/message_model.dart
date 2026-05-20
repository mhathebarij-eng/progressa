class MessageModel {
  final int id;
  final int conversationId;
  final int senderId;
  final String body;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.body,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      conversationId: json['conversation_id'],
      senderId: json['sender_id'],
      body: json['body'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
