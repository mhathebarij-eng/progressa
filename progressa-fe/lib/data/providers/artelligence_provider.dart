import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/config/app_config.dart';
import 'package:progressa/data/services/gemini_client_service.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/academic_provider.dart';
import 'package:progressa/data/providers/alert_provider.dart';

final artelligenceChatProvider =
    StateNotifierProvider<ArtelligenceChatNotifier, ArtelligenceChatState>((
      ref,
    ) {
      return ArtelligenceChatNotifier(ref);
    });

class ArtelligenceChatMessage {
  final String text;
  final bool isUser;
  ArtelligenceChatMessage(this.text, this.isUser);
}

class ArtelligenceChatState {
  final List<ArtelligenceChatMessage> messages;
  final bool isTyping;

  ArtelligenceChatState({required this.messages, this.isTyping = false});

  ArtelligenceChatState copyWith({
    List<ArtelligenceChatMessage>? messages,
    bool? isTyping,
  }) {
    return ArtelligenceChatState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}

class ArtelligenceChatNotifier extends StateNotifier<ArtelligenceChatState> {
  final GeminiClientService _geminiService;
  final Ref _ref;

  ArtelligenceChatNotifier(this._ref)
    : _geminiService = GeminiClientService(AppConfig.geminiApiKey),
      super(
        ArtelligenceChatState(
          messages: [
            ArtelligenceChatMessage(
              "Hello! I'm Gemini, your educational assistant. I have access to your current school data to help you better. How can I assist you today?",
              false,
            ),
          ],
        ),
      );

  String _buildContext() {
    final user = _ref.read(authStateProvider).value;
    final grades = _ref.read(gradesProvider).value ?? [];
    final attendance = _ref.read(attendancesProvider).value ?? [];
    final upcoming = _ref.read(upcomingSessionProvider);

    StringBuffer context = StringBuffer();
    context.writeln("User Role: ${user?.role ?? 'Unknown'}");
    if (user != null) {
      context.writeln("User Name: ${user.name}");
    }

    if (grades.isNotEmpty) {
      context.writeln("\nRECENT GRADES:");
      for (var g in grades.take(10)) {
        context.writeln("- ${g.subjectName}: ${g.score} (${g.term})");
      }
    }

    if (attendance.isNotEmpty) {
      context.writeln("\nATTENDANCE SUMMARY:");
      int absentCount = attendance.where((a) => a.status == 'absent').length;
      context.writeln("- Total Absences: $absentCount");
      if (attendance.isNotEmpty) {
        context.writeln(
          "- Latest: ${attendance.first.status} on ${attendance.first.date.toIso8601String().split('T').first}",
        );
      }
    }

    if (upcoming != null) {
      context.writeln("\nUPCOMING SESSION:");
      context.writeln(
        "- ${upcoming.subjectName} at ${upcoming.startTime} in ${upcoming.room ?? 'N/A'}",
      );
    }

    return context.toString();
  }

  Future<void> sendMessage(String text) async {
    state = state.copyWith(
      messages: [...state.messages, ArtelligenceChatMessage(text, true)],
      isTyping: true,
    );

    try {
      final context = _buildContext();
      final response = await _geminiService.sendMessage(text, context: context);
      state = state.copyWith(
        messages: [...state.messages, ArtelligenceChatMessage(response, false)],
        isTyping: false,
      );
    } catch (e) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          ArtelligenceChatMessage(
            "I'm having trouble connecting. Please try again.",
            false,
          ),
        ],
        isTyping: false,
      );
    }
  }
}
