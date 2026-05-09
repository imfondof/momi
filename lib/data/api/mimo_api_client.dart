import 'package:momi/data/api/dto/chat_completion_request.dart';
import 'package:momi/data/api/dto/chat_completion_response.dart';
import 'package:momi/data/api/dto/stream_chunk.dart';
import 'package:momi/data/api/dto/tts_request.dart';

abstract class MimoApiClient {
  /// Stream chat completion. Returns SSE chunks as a Stream.
  Stream<StreamChunk> chatCompletionStream(ChatCompletionRequest request);

  /// Non-streaming chat completion. Returns the full response at once.
  Future<ChatCompletionResponse> chatCompletion(ChatCompletionRequest request);

  /// Generate TTS audio. Returns base64-encoded audio data.
  Future<String> textToSpeech(TtsRequest request);

  /// Validate the API key by making a lightweight request.
  Future<bool> validateKey(String apiKey);
}
