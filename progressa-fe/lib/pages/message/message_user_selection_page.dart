import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/theme/app_theme.dart';
import 'package:progressa/data/providers/message_provider.dart';
import 'package:progressa/pages/message/message_conversation_page.dart';
import 'package:progressa/data/models/conversation_model.dart';

class MessageUserSelectionPage extends ConsumerWidget {
  const MessageUserSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau message')),
      body: contactsAsync.when(
        data: (users) {
          if (users.isEmpty) {
            return Center(child: const Text('Aucun contact'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final user = users[index];
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryColor.withValues(
                      alpha: 0.1,
                    ),
                    child: Text(
                      user.name is Map
                          ? (user.name['fr'] ??
                                user.name.values.firstOrNull ??
                                '')
                          : user.name.toString().isNotEmpty
                          ? (user.name is Map
                                    ? (user.name['fr'] ??
                                          user.name.values.firstOrNull ??
                                          '')
                                    : user.name.toString())[0]
                                .toUpperCase()
                          : '?',
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                  ),
                  title: Text(
                    user.name is Map
                        ? (user.name['fr'] ??
                              user.name.values.firstOrNull ??
                              '')
                        : user.name.toString(),
                  ),
                  subtitle: Text(user.role.toUpperCase()),
                  onTap: () {
                    // Create a "virtual" conversation to start chat
                    final virtualConversation = ConversationModel(
                      id: 0,
                      userOne: user, // Recipient
                      userTwo:
                          null, // Self will be handled in MessageConversationPage
                    );
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MessageConversationPage(
                          conversation: virtualConversation,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Erreur: $e')),
      ),
    );
  }
}
