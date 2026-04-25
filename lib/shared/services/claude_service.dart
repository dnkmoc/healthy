import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../models/models.dart';

class ClaudeService {
  final String apiKey;

  ClaudeService(this.apiKey);

  Future<String> sendMessage({
    required List<ChatMessage> history,
    required String userMessage,
    UserProfile? profile,
  }) async {
    final messages = <Map<String, String>>[];

    // Add conversation history (last 20 messages to stay within limits)
    final recentHistory = history.length > 20
        ? history.sublist(history.length - 20)
        : history;
    for (final msg in recentHistory) {
      messages.add({'role': msg.role, 'content': msg.content});
    }
    messages.add({'role': 'user', 'content': userMessage});

    final systemPrompt = _buildSystemPrompt(profile);

    final body = jsonEncode({
      'model': AppConstants.claudeModel,
      'max_tokens': AppConstants.claudeMaxTokens,
      'system': systemPrompt,
      'messages': messages,
    });

    final response = await http.post(
      Uri.parse(AppConstants.claudeApiUrl),
      headers: {
        'Content-Type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2023-06-01',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['content'][0]['text'] as String;
    } else {
      final error = jsonDecode(response.body);
      throw ClaudeException(
        error['error']?['message'] ?? 'API error ${response.statusCode}',
      );
    }
  }

  String _buildSystemPrompt(UserProfile? profile) {
    var prompt = AppConstants.healthCoachSystemPrompt;

    if (profile != null) {
      prompt += '''

\n## Current User Profile
- Name: ${profile.name}
- Age: ${profile.age} years
- Weight: ${profile.weightKg.toStringAsFixed(1)} kg
- Height: ${profile.heightCm.toStringAsFixed(0)} cm
- BMI: ${profile.bmi.toStringAsFixed(1)}
- Gender: ${profile.gender}
- Activity Level: ${profile.activityLevel}
- Fitness Goals: ${profile.fitnessGoals.join(', ')}
- Health Focus Areas: ${profile.organFocusAreas.join(', ')}

Always personalize your advice based on this profile.
''';
    }

    return prompt;
  }
}

class ClaudeException implements Exception {
  final String message;
  ClaudeException(this.message);

  @override
  String toString() => message;
}
