import 'package:flutter/material.dart';

/// Minimal text input field for chat/messaging interfaces
///
/// This widget provides a borderless input suitable for chat bubbles
/// and messaging UI. It has no visible borders or background.
///
/// Usage:
/// ```dart
/// ChatTextField(
///   hint: 'Type a message...',
///   controller: messageController,
///   onSubmit: _sendMessage,
/// )
/// ```
class ChatTextField extends StatelessWidget {
  final String? hint;
  final TextEditingController? controller;
  final VoidCallback? onSubmit;
  final int? maxLines;
  final bool enabled;
  final FocusNode? focusNode;

  const ChatTextField({
    super.key,
    this.hint,
    this.controller,
    this.onSubmit,
    this.maxLines = 1,
    this.enabled = true,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      enabled: enabled,
      focusNode: focusNode,
      decoration: InputDecoration(
        hintText: hint,
        border: InputBorder.none,
        focusedBorder: InputBorder.none,
        enabledBorder: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      onSubmitted: (_) => onSubmit?.call(),
    );
  }
}
