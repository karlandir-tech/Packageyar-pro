import 'dart:convert';

import 'package:http/http.dart' as http;

/// Calls the PackageYar backend. The OpenAI secret is never stored in the app.
class AiAssistantService {
  AiAssistantService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const String _baseUrl = String.fromEnvironment(
    'PACKAGEYAR_AI_API_BASE_URL',
    defaultValue: '',
  );

  bool get isConfigured => _baseUrl.trim().isNotEmpty;

  Future<bool> isOnlineReady() async {
    if (!isConfigured) return false;
    try {
      final base = _baseUrl.trim().replaceFirst(RegExp(r'/+
  Future<String> ask({
    required String question,
    required String knowledgeContext,
    required List<Map<String, String>> history,
  }) async {
    if (!isConfigured) {
      throw const AiAssistantException(
        'نشانی سرور دستیار هوشمند هنوز تنظیم نشده است. زیرساخت سرور باید مستقر و سپس نشانی آن در زمان ساخت APK ثبت شود.',
      );
    }

    final base = _baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/v1/assistant/chat');
    final response = await _client
        .post(
          uri,
          headers: const {'Content-Type': 'application/json; charset=utf-8'},
          body: jsonEncode({
            'question': question,
            'knowledge_context': knowledgeContext,
            'history': history.take(12).toList(),
          }),
        )
        .timeout(const Duration(seconds: 60));

    Map<String, dynamic> payload = {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) payload = decoded;
    } catch (_) {}

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = (payload['error'] ?? 'ارتباط با سرور ناموفق بود.')
          .toString();
      throw AiAssistantException(message);
    }

    final answer = (payload['answer'] ?? '').toString().trim();
    if (answer.isEmpty) {
      throw const AiAssistantException('پاسخ معتبری از سرور دریافت نشد.');
    }
    return answer;
  }

  void dispose() => _client.close();
}

class AiAssistantException implements Exception {
  const AiAssistantException(this.message);
  final String message;

  @override
  String toString() => message;
}
), '');
      final response = await _client.get(Uri.parse('$base/health'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) return false;
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map && decoded['status'] == 'ok' && decoded['configured'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<String> ask({
    required String question,
    required String knowledgeContext,
    required List<Map<String, String>> history,
  }) async {
    if (!isConfigured) {
      throw const AiAssistantException(
        'نشانی سرور دستیار هوشمند هنوز تنظیم نشده است. زیرساخت سرور باید مستقر و سپس نشانی آن در زمان ساخت APK ثبت شود.',
      );
    }

    final base = _baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base/v1/assistant/chat');
    final response = await _client
        .post(
          uri,
          headers: const {'Content-Type': 'application/json; charset=utf-8'},
          body: jsonEncode({
            'question': question,
            'knowledge_context': knowledgeContext,
            'history': history.take(12).toList(),
          }),
        )
        .timeout(const Duration(seconds: 60));

    Map<String, dynamic> payload = {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) payload = decoded;
    } catch (_) {}

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = (payload['error'] ?? 'ارتباط با سرور ناموفق بود.')
          .toString();
      throw AiAssistantException(message);
    }

    final answer = (payload['answer'] ?? '').toString().trim();
    if (answer.isEmpty) {
      throw const AiAssistantException('پاسخ معتبری از سرور دریافت نشد.');
    }
    return answer;
  }

  void dispose() => _client.close();
}

class AiAssistantException implements Exception {
  const AiAssistantException(this.message);
  final String message;

  @override
  String toString() => message;
}
