import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/message_provider.dart';
import 'package:progressa/pages/message/message_conversation_page.dart';
import 'package:progressa/pages/message/message_user_selection_page.dart';
import 'package:intl/intl.dart';

class MessageInboxPage extends ConsumerWidget {
  const MessageInboxPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationsProvider);
    final currentUser = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MessageUserSelectionPage(),
              ),
            ),
          ),
        ],
      ),
      body: conversationsAsync.when(
        data: (conversations) {
          if (conversations.isEmpty) {
            return Center(child: const Text('Aucun message'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: conversations.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final conversation = conversations[index];
              final otherUser = conversation.userOne?.id == currentUser?.id
                  ? conversation.userTwo
                  : conversation.userOne;

              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.1),
                  ),
                ),
                child: ListTile(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          MessageConversationPage(conversation: conversation),
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.2),
                    child: Text(
                      otherUser?.name != null
                          ? (otherUser!.name is Map
                                    ? (otherUser.name['fr'] ??
                                          otherUser.name.values.firstOrNull ??
                                          '')
                                    : otherUser.name.toString())[0]
                                .toUpperCase()
                          : '?',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    otherUser?.name != null
                        ? (otherUser!.name is Map
                              ? (otherUser.name['fr'] ??
                                    otherUser.name.values.firstOrNull ??
                                    '')
                              : otherUser.name.toString())
                        : 'Utilisateur inconnu',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    conversation.lastMessage?.body ?? 'Aucun message',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                      fontSize: 13,
                    ),
                  ),
                  trailing: conversation.lastMessage != null
                      ? Text(
                          DateFormat.Hm().format(
                            conversation.lastMessage!.createdAt,
                          ),
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodySmall?.color,
                            fontSize: 11,
                          ),
                        )
                      : null,
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) =>
            Center(child: Text('Erreur lors du chargement des messages: $e')),
      ),
    );
  }
}
