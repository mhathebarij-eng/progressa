import 'package:progressa/data/models/user_model.dart';
import 'package:progressa/data/models/message_model.dart';

class ConversationModel {
  final int id;
  final UserModel? userOne;
  final UserModel? userTwo;
  final MessageModel? lastMessage;

  ConversationModel({
    required this.id,
    this.userOne,
    this.userTwo,
    this.lastMessage,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'],
      userOne: json['user_one'] != null
          ? UserModel.fromJson(json['user_one'])
          : null,
      userTwo: json['user_two'] != null
          ? UserModel.fromJson(json['user_two'])
          : null,
      lastMessage:
          json['messages'] != null && (json['messages'] as List).isNotEmpty
          ? MessageModel.fromJson(json['messages'][0])
          : null,
    );
  }
}
