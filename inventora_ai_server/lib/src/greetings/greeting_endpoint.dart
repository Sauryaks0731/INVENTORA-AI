import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

class GreetingEndpoint extends Endpoint {
  @override
  bool get requireLogin => false;

  Future<String> hello(Session session) async {
    return 'Hello from INVENTORA AI!';
  }

  Future<String> generateIdea(Session session, String idea) async {
    final apiKey = session.passwords['geminiApiKey'];

    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Gemini API key is missing.');
    }

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-lite:generateContent',
    );

    final prompt =
        '''
You are INVENTORA AI, a creative invention assistant.

Create a practical, original invention based on this problem:

$idea

Return the response using these exact headings:

PRODUCT NAME
Give a short, memorable product name of 2-4 words.

TAGLINE
A catchy one-line tagline.

PROBLEM
Explain the problem.

INVENTION CONCEPT
Explain the proposed invention.

PRODUCT VISUAL DESCRIPTION
Describe the product's appearance, shape, materials and design.

HOW IT WORKS
Explain the working step by step.

COMPONENTS REQUIRED
List the required components.

COMPONENT VISUAL GUIDE
Explain the important components and their positions.

PROTOTYPE BUILDING PLAN
Give a beginner-friendly prototype plan.

POSSIBLE CHALLENGES & LIMITATIONS
Mention realistic limitations.

FUTURE IMPROVEMENTS
Suggest future improvements.

Keep the explanation clear, practical and creative.
''';

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
            ],
          },
        ],
        'generationConfig': {
          'temperature': 0.8,
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gemini API Error ${response.statusCode}: ${response.body}',
      );
    }

    final data = jsonDecode(response.body);
    final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];

    if (text == null) {
      throw Exception('Gemini returned an empty response.');
    }

    return text.toString();
  }

  Future<String> generatePrototypeImage(
    Session session,
    String productName,
    String visualDescription,
  ) async {
    final apiToken = session.passwords['cloudflareApiToken'];
    final accountId = session.passwords['cloudflareAccountId'];

    if (apiToken == null || apiToken.isEmpty) {
      throw Exception('Cloudflare API token is missing.');
    }

    if (accountId == null || accountId.isEmpty) {
      throw Exception('Cloudflare Account ID is missing.');
    }

    final url = Uri.parse(
      'https://api.cloudflare.com/client/v4/accounts/$accountId/ai/run/@cf/black-forest-labs/flux-1-schnell',
    );

    final prompt =
        '''
Create a highly realistic professional 3D industrial product render.

Product name: $productName

Product description: $visualDescription

Show the complete invention as a realistic physical product.
Use accurate proportions, realistic materials, detailed components,
professional studio lighting, a clean neutral background,
and premium commercial product photography.

Show only the product, without text, labels or watermarks.
''';

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiToken',
      },
      body: jsonEncode({
        'prompt': prompt,
        'num_steps': 4,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Cloudflare Image API Error ${response.statusCode}: ${response.body}',
      );
    }

    final data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw Exception(
        'Cloudflare image generation failed: ${data['errors']}',
      );
    }

    final imageData = data['result']?['image'];

    if (imageData == null || imageData.toString().isEmpty) {
      throw Exception('No image returned by Cloudflare.');
    }

    return imageData.toString();
  }
}
