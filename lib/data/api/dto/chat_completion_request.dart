class ChatCompletionRequest {
  const ChatCompletionRequest({
    required this.model,
    required this.messages,
    this.stream = true,
    this.thinkingEnabled = true,
    this.temperature,
    this.maxTokens,
    this.audio,
  });

  final String model;
  final List<RequestMessage> messages;
  final bool stream;
  final bool thinkingEnabled;
  final double? temperature;
  final int? maxTokens;
  final AudioConfig? audio;
}

class RequestMessage {
  const RequestMessage({
    required this.role,
    required this.content,
    this.reasoningContent,
  });

  final String role;
  final String content;
  final String? reasoningContent;
}

class AudioConfig {
  const AudioConfig({
    this.format = 'wav',
    this.voice,
  });

  final String format;
  final String? voice;
}
