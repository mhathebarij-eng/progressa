import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/conversation_model.dart';
import 'package:progressa/data/models/message_model.dart';
import 'package:progressa/data/repositories/message_repository.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/user_model.dart';

final messageRepositoryProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return MessageRepositoryImpl(apiClient);
});

final conversationsProvider = FutureProvider<List<ConversationModel>>((
  ref,
) async {
  final repository = ref.watch(messageRepositoryProvider);
  return repository.getConversations();
});

final conversationMessagesProvider =
    FutureProvider.family<List<MessageModel>, int>((ref, conversationId) async {
      final repository = ref.watch(messageRepositoryProvider);
      return repository.getMessages(conversationId);
    });

final contactsProvider = FutureProvider<List<UserModel>>((ref) async {
  final repository = ref.watch(messageRepositoryProvider);
  return repository.getContacts();
});
