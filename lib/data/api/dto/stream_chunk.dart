class StreamChunk {
  const StreamChunk({
    this.content,
    this.reasoningContent,
    this.finishReason,
    this.usage,
    this.audioData,
  });

  final String? content;
  final String? reasoningContent;
  final String? finishReason;
  final ChunkUsage? usage;
  final String? audioData; // base64 encoded audio for TTS

  bool get isFinished => finishReason != null;
}

class ChunkUsage {
  const ChunkUsage({
    required this.promptTokens,
    required this.completionTokens,
    this.reasoningTokens,
  });

  final int promptTokens;
  final int completionTokens;
  final int? reasoningTokens;
}
