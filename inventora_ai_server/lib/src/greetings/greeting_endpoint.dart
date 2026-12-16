import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class GreetingEndpoint extends Endpoint {
  Future<Greeting> hello(Session session, String name) async {
    return Greeting(
      message: 'Hello $name',
      author: 'Serverpod',
      timestamp: DateTime.now(),
    );
  }

  Future<String> generateIdea(Session session, String idea) async {
    if (idea.trim().isEmpty) {
      throw Exception('Please enter an idea.');
    }

    final apiKey = session.serverpod.getPassword('geminiApiKey');

    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Gemini API key is missing.');
    }

    final response = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent',
      ),
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text':
                    'You are INVENTORA AI. Help turn this invention idea into a practical project. Explain: 1. Concept 2. How it works 3. Components required 4. Prototype plan 5. Possible challenges and limitations. Use simple language. Idea: $idea',
              },
            ],
          },
        ],
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini API error: ${response.body}');
    }

    final data = jsonDecode(response.body);
    final candidates = data['candidates'];

    if (candidates is! List || candidates.isEmpty) {
      throw Exception('Gemini did not return a result.');
    }

    final parts = candidates[0]['content']['parts'];

    if (parts is! List || parts.isEmpty) {
      throw Exception('Gemini response was empty.');
    }

    return parts[0]['text'] as String;
  }
}
