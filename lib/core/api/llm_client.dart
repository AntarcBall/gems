import 'package:google_generative_ai/google_generative_ai.dart';

abstract class LlmClient {
  Future<String> analyze(String text, String systemPrompt, String apiKey, String modelName);
  Stream<String> analyzeStream(String text, String systemPrompt, String apiKey, String modelName);
}

class GeminiLlmClient implements LlmClient {
  @override
  Future<String> analyze(String text, String systemPrompt, String apiKey, String modelName) async {
    try {
      final model = GenerativeModel(
        model: modelName, 
        apiKey: apiKey,
        systemInstruction: Content.system(systemPrompt),
      );

      final content = [Content.text(text)];
      final response = await model.generateContent(content);

      if (response.text != null) {
        return response.text!;
      } else {
        throw Exception('No response from Gemini API');
      }
    } catch (e) {
      throw Exception('Gemini API Error: $e');
    }
  }

  @override
  Stream<String> analyzeStream(String text, String systemPrompt, String apiKey, String modelName) async* {
    try {
      final model = GenerativeModel(
        model: modelName, 
        apiKey: apiKey,
        systemInstruction: Content.system(systemPrompt),
      );

      final content = [Content.text(text)];
      final responseStream = model.generateContentStream(content);

      await for (final chunk in responseStream) {
        final delta = chunk.text;
        if (delta != null && delta.isNotEmpty) {
          yield delta;
        }
      }
    } catch (e) {
      throw Exception('Gemini API Streaming Error: $e');
    }
  }
}
