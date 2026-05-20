import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiClientService {
  final String apiKey;
  late final GenerativeModel _model;
  ChatSession? _chatSession;

  GeminiClientService(this.apiKey) {
    _model = GenerativeModel(
      model: 'gemini-3-flash-preview',
      apiKey: apiKey,
      systemInstruction: Content.system(
        "You are Gemini, a helpful educational assistant for the Progressa platform. "
        "You must ONLY discuss topics related to education, school, academic advice, "
        "and student success. If a user asks about anything else (e.g., entertainment, "
        "general news, sports, etc.), politely decline and explain that you are dedicated "
        "to helping with their school-related needs.",
      ),
    );
  }

  Future<String> sendMessage(String text, {String? context}) async {
    try {
      _chatSession ??= _model.startChat();

      String prompt = text;
      if (context != null && _chatSession!.history.isEmpty) {
        // Inject context only into the first message of the session to save tokens
        prompt = "### CONTEXT ###\n$context\n### END CONTEXT ###\n\n$text";
      }

      final response = await _chatSession!.sendMessage(Content.text(prompt));
      return response.text ?? "I'm sorry, I couldn't generate a response.";
    } catch (e) {
      return "Gemini Error: ${e.toString()}";
    }
  }

  void resetChat() {
    _chatSession = null;
  }
}
