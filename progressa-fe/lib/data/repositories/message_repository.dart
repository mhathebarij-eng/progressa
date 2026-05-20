import 'dart:convert';

import 'package:progressa/core/network/api_client.dart';
import 'package:progressa/core/storage/local_store.dart';
import 'package:progressa/data/models/conversation_model.dart';
import 'package:progressa/data/models/message_model.dart';
import 'package:progressa/data/models/user_model.dart';

abstract class MessageRepository {
  Future<List<ConversationModel>> getConversations();
  Future<List<MessageModel>> getMessages(int conversationId);
  Future<MessageModel?> sendMessage(int recipientId, String body);
  Future<List<UserModel>> getContacts();
}

class MessageRepositoryImpl implements MessageRepository {
  static const String _conversationsCacheKey = 'cached_conversations';
  static const String _messagesCachePrefix = 'cached_messages_';

  final ApiClient apiClient;

  MessageRepositoryImpl(this.apiClient);

  @override
  Future<List<ConversationModel>> getConversations() async {
    try {
      final response = await apiClient.dio.get('/conversations');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        await LocalStore.saveData(_conversationsCacheKey, jsonEncode(data));
        return data.map((c) => ConversationModel.fromJson(c)).toList();
      }
    } catch (e) {
      // Offline fallback
      final cached = await LocalStore.getData(_conversationsCacheKey);
      if (cached != null) {
        final List<dynamic> data = jsonDecode(cached);
        return data.map((c) => ConversationModel.fromJson(c)).toList();
      }
    }
    return [];
  }

  @override
  Future<List<MessageModel>> getMessages(int conversationId) async {
    final cacheKey = '$_messagesCachePrefix$conversationId';
    try {
      final response = await apiClient.dio.get(
        '/conversations/$conversationId',
      );
      if (response.statusCode == 200) {
        final List<dynamic> messages = response.data['messages'];
        await LocalStore.saveData(cacheKey, jsonEncode(messages));
        return messages.map((m) => MessageModel.fromJson(m)).toList();
      }
    } catch (e) {
      // Offline fallback
      final cached = await LocalStore.getData(cacheKey);
      if (cached != null) {
        final List<dynamic> data = jsonDecode(cached);
        return data.map((m) => MessageModel.fromJson(m)).toList();
      }
    }
    return [];
  }

  @override
  Future<MessageModel?> sendMessage(int recipientId, String body) async {
    try {
      final response = await apiClient.dio.post(
        '/messages',
        data: {'recipient_id': recipientId, 'body': body},
      );
      if (response.statusCode == 201) {
        // Invalidate conversations cache so the list refreshes
        await LocalStore.clearData(_conversationsCacheKey);
        return MessageModel.fromJson(response.data);
      }
    } catch (e) {
      // Handle error
    }
    return null;
  }

  @override
  Future<List<UserModel>> getContacts() async {
    try {
      final response = await apiClient.dio.get('/contacts');
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((u) => UserModel.fromJson(u))
            .toList();
      }
    } catch (e) {
      // Handle error
    }
    return [];
  }
}
