import 'package:uuid/uuid.dart';
import 'package:momi/core/utils/logger.dart';
import 'package:momi/data/api/dto/chat_completion_request.dart';
import 'package:momi/data/api/dto/stream_chunk.dart';
import 'package:momi/data/api/mimo_api_client.dart';
import 'package:momi/data/repositories/conversation_repository.dart';
import 'package:momi/data/repositories/message_repository.dart';
import 'package:momi/domain/enums/message_role.dart';
import 'package:momi/domain/models/chat_config.dart';
import 'package:momi/domain/models/message.dart';

class ChatService {
  ChatService(this._apiClient, this._messageRepo, this._conversationRepo);

  final MimoApiClient _apiClient;
  final MessageRepository _messageRepo;
  final ConversationRepository _conversationRepo;
  final _uuid = const Uuid();

  /// Send a user message and stream back the assistant response.
  Stream<StreamChunk> sendMessage({
    required String conversationId,
    required String content,
    required ChatConfig config,
  }) async* {
    // 1. Save user message
    final userMessage = Message(
      id: _uuid.v4(),
      conversationId: conversationId,
      role: MessageRole.user,
      content: content,
      createdAt: DateTime.now(),
    );
    await _messageRepo.create(userMessage);

    // 2. Update conversation timestamp
    await _conversationRepo.updateTimestamp(conversationId);

    // 3. Build request from history
    final request = await _buildRequest(
      conversationId: conversationId,
      config: config,
    );

    // 4. Stream response and collect content
    final contentBuffer = StringBuffer();
    final reasoningBuffer = StringBuffer();

    await for (final chunk in _apiClient.chatCompletionStream(request)) {
      if (chunk.content != null) contentBuffer.write(chunk.content);
      if (chunk.reasoningContent != null) reasoningBuffer.write(chunk.reasoningContent);

      yield chunk;
    }

    // 5. Save assistant message after stream completes
    final assistantMessage = Message(
      id: _uuid.v4(),
      conversationId: conversationId,
      role: MessageRole.assistant,
      content: contentBuffer.toString(),
      reasoningContent: reasoningBuffer.isNotEmpty ? reasoningBuffer.toString() : null,
      createdAt: DateTime.now(),
    );
    await _messageRepo.create(assistantMessage);
    await _conversationRepo.updateTimestamp(conversationId);

    // 6. Auto-generate title on first exchange
    await _maybeGenerateTitle(
      conversationId: conversationId,
      userContent: content,
      assistantContent: contentBuffer.toString(),
    );
  }

  /// Generate conversation title after the first user-assistant exchange.
  Future<void> _maybeGenerateTitle({
    required String conversationId,
    required String userContent,
    required String assistantContent,
  }) async {
    try {
      final conversation = await _conversationRepo.getById(conversationId);

      // Only generate if title is still the default
      if (conversation.title != '新对话') return;

      AppLogger.info('Generating title for conversation $conversationId');

      final response = await _apiClient.chatCompletion(ChatCompletionRequest(
        model: 'mimo-v2-flash',
        messages: [
          const RequestMessage(
            role: 'system',
            content: '你是一个标题生成器。根据用户和助手的对话内容，生成一个简短的标题。要求：不超过20个字，不加标点，不加引号，直接输出标题文本。',
          ),
          RequestMessage(
            role: 'user',
            content: '用户: $userContent\n助手: ${assistantContent.length > 200 ? '${assistantContent.substring(0, 200)}...' : assistantContent}',
          ),
        ],
        stream: false,
        thinkingEnabled: false,
        maxTokens: 50,
      ));

      var title = response.content.trim();
      title = _cleanTitle(title);

      if (title.isNotEmpty && title.length <= 30) {
        await _conversationRepo.updateTitle(conversationId, title);
        AppLogger.info('Title updated: $title');
      }
    } catch (e) {
      // Title generation failure is non-critical, just log it
      AppLogger.error('Title generation failed', error: e);
    }
  }

  String _cleanTitle(String raw) {
    // Remove common quote characters from both ends
    const quotes = '“”‘’「」«»"\'';
    var result = raw;
    while (result.isNotEmpty && quotes.contains(result[0])) {
      result = result.substring(1);
    }
    while (result.isNotEmpty && quotes.contains(result[result.length - 1])) {
      result = result.substring(0, result.length - 1);
    }
    // Remove trailing punctuation
    result = result.replaceAll(RegExp(r'[。！？.!?]+$'), '');
    return result.trim();
  }

  Future<ChatCompletionRequest> _buildRequest({
    required String conversationId,
    required ChatConfig config,
  }) async {
    final history = await _messageRepo.getByConversation(conversationId);

    final messages = history.map((m) => RequestMessage(
      role: m.role.value,
      content: m.content,
      reasoningContent: m.reasoningContent,
    )).toList();

    return ChatCompletionRequest(
      model: config.model.modelId,
      messages: messages,
      stream: true,
      thinkingEnabled: config.thinkingEnabled,
      temperature: config.temperature,
      maxTokens: config.maxTokens,
    );
  }
}
