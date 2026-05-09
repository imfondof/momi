import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:momi/core/constants/model_constants.dart';
import 'package:momi/data/repositories/conversation_repository.dart';
import 'package:momi/data/repositories/message_repository.dart';
import 'package:momi/domain/enums/message_role.dart';
import 'package:momi/domain/models/chat_config.dart';
import 'package:momi/domain/models/message.dart';
import 'package:momi/domain/services/chat_service.dart';
import 'package:momi/features/chat/bloc/chat_event.dart';
import 'package:momi/features/chat/bloc/chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required ChatService chatService,
    required MessageRepository messageRepo,
    required ConversationRepository conversationRepo,
    required String conversationId,
  })  : _chatService = chatService,
        _messageRepo = messageRepo,
        _conversationRepo = conversationRepo,
        _conversationId = conversationId,
        super(const ChatState.initial()) {
    on<LoadMessages>(_onLoad);
    on<SendMessage>(_onSendMessage);
    on<StopGeneration>(_onStopGeneration);
    on<ToggleThinking>(_onToggleThinking);
    on<ChangeModel>(_onChangeModel);
  }

  final ChatService _chatService;
  final MessageRepository _messageRepo;
  final ConversationRepository _conversationRepo;
  final String _conversationId;
  StreamSubscription? _streamSub;

  ChatConfig _config = ChatConfig(
    model: MimoModelId.mimoV2_5Pro,
    thinkingEnabled: true,
  );

  Future<void> _onLoad(LoadMessages event, Emitter<ChatState> emit) async {
    emit(const ChatState.loading());
    final conversation = await _conversationRepo.getById(_conversationId);
    final model = MimoModelId.values.firstWhere(
      (m) => m.modelId == conversation.modelId,
      orElse: () => MimoModelId.mimoV2_5Pro,
    );
    _config = _config.copyWith(
      model: model,
      thinkingEnabled: conversation.thinkingEnabled,
    );
    final messages = await _messageRepo.getByConversation(_conversationId);
    emit(ChatState.loaded(messages: messages, config: _config));
  }

  Future<void> _onSendMessage(SendMessage event, Emitter<ChatState> emit) async {
    final current = state;
    if (!current.maybeWhen(loaded: (_, _, _, _, _) => true, orElse: () => false)) return;

    current.maybeWhen(
      loaded: (messages, _, _, _, _) {
        emit(ChatState.loaded(
          messages: messages,
          isGenerating: true,
          streamingContent: '',
          streamingReasoning: '',
          config: _config,
        ));
      },
      orElse: () {},
    );

    final contentBuffer = StringBuffer();
    final reasoningBuffer = StringBuffer();

    try {
      await _streamSub?.cancel();
      final stream = _chatService.sendMessage(
        conversationId: _conversationId,
        content: event.content,
        config: _config,
      );
      final completer = Completer<void>();

      _streamSub = stream.listen(
        (chunk) {
          if (chunk.content != null) contentBuffer.write(chunk.content);
          if (chunk.reasoningContent != null) reasoningBuffer.write(chunk.reasoningContent);

          state.maybeWhen(
            loaded: (messages, _, _, _, _) {
              emit(ChatState.loaded(
                messages: messages,
                isGenerating: true,
                streamingContent: contentBuffer.toString(),
                streamingReasoning: reasoningBuffer.toString(),
                config: _config,
              ));
            },
            orElse: () {},
          );
        },
        onError: (error) {
          state.maybeWhen(
            loaded: (messages, _, _, _, _) {
              emit(ChatState.loaded(
                messages: messages,
                isGenerating: false,
                streamingContent: '',
                streamingReasoning: '',
                config: _config,
              ));
            },
            orElse: () {},
          );
          if (!completer.isCompleted) {
            completer.completeError(error);
          }
        },
        onDone: () {
          if (!completer.isCompleted) {
            completer.complete();
          }
        },
      );

      await completer.future;

      final messages = await _messageRepo.getByConversation(_conversationId);
      await _maybeUpdateConversationTitle(messages);
      if (!isClosed) {
        emit(ChatState.loaded(
          messages: messages,
          isGenerating: false,
          streamingContent: '',
          streamingReasoning: '',
          config: _config,
        ));
      }
    } catch (e) {
      state.maybeWhen(
        loaded: (messages, _, _, _, _) {
          emit(ChatState.loaded(
            messages: messages,
            isGenerating: false,
            streamingContent: '',
            streamingReasoning: '',
            config: _config,
          ));
        },
        orElse: () {},
      );
    } finally {
      _streamSub = null;
    }
  }

  Future<void> _maybeUpdateConversationTitle(List<Message> messages) async {
    final hasUser = messages.any((m) => m.role == MessageRole.user);
    final hasAssistant = messages.any((m) => m.role == MessageRole.assistant);
    if (!hasUser || !hasAssistant) return;

    final conversation = await _conversationRepo.getById(_conversationId);
    if (conversation.title != '新对话') return;

    final firstUser = messages.firstWhere(
      (m) => m.role == MessageRole.user && m.content.trim().isNotEmpty,
      orElse: () => messages.first,
    );
    final raw = firstUser.content.trim().replaceAll('\n', ' ');
    if (raw.isEmpty) return;

    const maxLen = 18;
    final title = raw.length > maxLen ? '${raw.substring(0, maxLen)}...' : raw;
    await _conversationRepo.updateTitle(_conversationId, title);
  }

  Future<void> _onStopGeneration(StopGeneration event, Emitter<ChatState> emit) async {
    await _streamSub?.cancel();
    _streamSub = null;

    if (!state.maybeWhen(loaded: (_, _, _, _, _) => true, orElse: () => false)) return;

    final messages = await _messageRepo.getByConversation(_conversationId);
    if (!isClosed) {
      emit(ChatState.loaded(
        messages: messages,
        isGenerating: false,
        streamingContent: '',
        streamingReasoning: '',
        config: _config,
      ));
    }
  }

  void _onToggleThinking(ToggleThinking event, Emitter<ChatState> emit) {
    _config = _config.copyWith(thinkingEnabled: !_config.thinkingEnabled);
    state.maybeWhen(
      loaded: (messages, isGenerating, streamingContent, streamingReasoning, _) {
        emit(ChatState.loaded(
          messages: messages,
          isGenerating: isGenerating,
          streamingContent: streamingContent,
          streamingReasoning: streamingReasoning,
          config: _config,
        ));
      },
      orElse: () {},
    );
  }

  void _onChangeModel(ChangeModel event, Emitter<ChatState> emit) {
    final model = MimoModelId.values.firstWhere(
      (m) => m.modelId == event.modelId,
      orElse: () => MimoModelId.mimoV2_5Pro,
    );
    _config = _config.copyWith(model: model);
    state.maybeWhen(
      loaded: (messages, isGenerating, streamingContent, streamingReasoning, _) {
        emit(ChatState.loaded(
          messages: messages,
          isGenerating: isGenerating,
          streamingContent: streamingContent,
          streamingReasoning: streamingReasoning,
          config: _config,
        ));
      },
      orElse: () {},
    );
  }

  @override
  Future<void> close() {
    _streamSub?.cancel();
    return super.close();
  }
}
