class ChatCompletionResponse {
  const ChatCompletionResponse({
    required this.content,
    this.reasoningContent,
    this.finishReason,
    this.usage,
    this.audioData,
  });

  final String content;
  final String? reasoningContent;
  final String? finishReason;
  final ResponseUsage? usage;
  final String? audioData;
}

class ResponseUsage {
  const ResponseUsage({
    required this.promptTokens,
    required this.completionTokens,
    this.reasoningTokens,
  });

  final int promptTokens;
  final int completionTokens;
  final int? reasoningTokens;
}
