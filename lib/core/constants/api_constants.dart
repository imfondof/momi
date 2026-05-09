abstract class ApiConstants {
  static const String openAiBaseUrl = 'https://api.xiaomimimo.com/v1';
  static const String anthropicBaseUrl = 'https://api.xiaomimimo.com/anthropic/v1';

  static const String chatCompletionsPath = '/chat/completions';
  static const String messagesPath = '/messages';

  static const String openAiKeyHeader = 'Authorization';
  static const String anthropicKeyHeader = 'api-key';
  static const String contentTypeHeader = 'Content-Type';
  static const String jsonContentType = 'application/json';
}
