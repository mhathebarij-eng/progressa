import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/conversation_model.dart';
import 'package:progressa/data/models/message_model.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/message_provider.dart';
import 'package:progressa/core/widgets/message/chat_text_field.dart';

class MessageConversationPage extends ConsumerStatefulWidget {
  final ConversationModel conversation;

  const MessageConversationPage({super.key, required this.conversation});

  @override
  ConsumerState<MessageConversationPage> createState() =>
      _MessageConversationPageState();
}

class _MessageConversationPageState
    extends ConsumerState<MessageConversationPage> {
  late int _activeConversationId;
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _activeConversationId = widget.conversation.id;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final currentUser = ref.read(authStateProvider).value;
    final otherUser = widget.conversation.userOne?.id == currentUser?.id
        ? widget.conversation.userTwo
        : widget.conversation.userOne;

    if (otherUser == null) return;

    _controller.clear();

    final message = await ref
        .read(messageRepositoryProvider)
        .sendMessage(otherUser.id, text);

    if (message != null) {
      if (_activeConversationId == 0) {
        setState(() {
          _activeConversationId = message.conversationId;
        });
      }
      // Refresh messages for THIS conversation
      ref.invalidate(conversationMessagesProvider(_activeConversationId));
      // Refresh the main conversation list
      ref.invalidate(conversationsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = _activeConversationId == 0
        ? const AsyncValue.data(<MessageModel>[])
        : ref.watch(conversationMessagesProvider(_activeConversationId));

    final currentUser = ref.watch(authStateProvider).value;
    final otherUser = widget.conversation.userOne?.id == currentUser?.id
        ? widget.conversation.userTwo
        : widget.conversation.userOne;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              otherUser?.name != null
                  ? (otherUser!.name is Map
                        ? (otherUser.name['fr'] ??
                              otherUser.name.values.firstOrNull ??
                              '')
                        : otherUser.name.toString())
                  : 'Messages',
            ),
            Text(
              _getRoleName(otherUser?.role ?? 'none').toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) => ListView.builder(
                padding: const EdgeInsets.all(16),
                reverse: true, // Show latest at bottom
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[messages.length - 1 - index];
                  final isMe = message.senderId == currentUser?.id;

                  return Align(
                    alignment: isMe
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isMe
                            ? Theme.of(context).primaryColor
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isMe ? 16 : 0),
                          bottomRight: Radius.circular(isMe ? 0 : 16),
                        ),
                      ),
                      child: Text(
                        message.body,
                        style: TextStyle(
                          color: isMe
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Erreur: $e')),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).cardColor,
            child: Row(
              children: [
                Expanded(
                  child: ChatTextField(
                    controller: _controller,
                    hint: 'Écrire un message...',
                    onSubmit: _send,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _send,
                  icon: Icon(
                    Icons.send_rounded,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getRoleName(String role) {
    final Map<String, String> roles = {
      'admin': 'Administrateur',
      'teacher': 'Enseignant',
      'student': 'Élève',
      'parent': 'Parent',
    };
    return roles[role.toLowerCase()] ?? role;
  }
}
