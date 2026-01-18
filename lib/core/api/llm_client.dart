import 'dart:convert';
import 'package:http/http.dart' as http;

abstract class LlmClient {
  Future<String> analyze(String text, String systemPrompt, String apiKey);
}

class OpenAiLlmClient implements LlmClient {
  @override
  Future<String> analyze(String text, String systemPrompt, String apiKey) async {
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo', // Cost-effective default
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': text},
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content'].toString().trim();
      } else {
        throw Exception('API Error: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      throw Exception('Network or API Error: $e');
    }
  }
}
