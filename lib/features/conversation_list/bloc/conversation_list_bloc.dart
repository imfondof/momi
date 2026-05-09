import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:momi/data/repositories/conversation_repository.dart';
import 'package:momi/data/repositories/settings_repository.dart';
import 'package:momi/domain/models/conversation.dart';
import 'package:momi/features/conversation_list/bloc/conversation_list_event.dart';
import 'package:momi/features/conversation_list/bloc/conversation_list_state.dart';

class ConversationListBloc extends Bloc<ConversationListEvent, ConversationListState> {
  ConversationListBloc(this._conversationRepo, this._settingsRepo)
      : super(const ConversationListState.initial()) {
    on<LoadConversations>(_onLoad);
    on<ConversationsUpdated>(_onUpdated);
    on<CreateConversation>(_onCreate);
    on<DeleteConversation>(_onDelete);
  }

  final ConversationRepository _conversationRepo;
  final SettingsRepository _settingsRepo;
  StreamSubscription? _subscription;
  final _uuid = const Uuid();

  Future<void> _onLoad(
    LoadConversations event,
    Emitter<ConversationListState> emit,
  ) async {
    // Only set up stream once
    _subscription ??= _conversationRepo.watchAll().listen((conversations) {
      if (!isClosed) {
        // Directly emit via a microtask to avoid re-triggering the handler
        add(ConversationsUpdated(conversations));
      }
    });

    // Initial load
    final conversations = await _conversationRepo.watchAll().first;
    emit(ConversationListState.loaded(conversations));
  }

  void _onUpdated(ConversationsUpdated event, Emitter<ConversationListState> emit) {
    emit(ConversationListState.loaded(event.conversations));
  }

  Future<void> _onCreate(
    CreateConversation event,
    Emitter<ConversationListState> emit,
  ) async {
    final model = _settingsRepo.getSelectedModel();
    final thinking = _settingsRepo.getThinkingEnabled();

    final conversation = Conversation(
      id: _uuid.v4(),
      title: '新对话',
      modelId: model.modelId,
      thinkingEnabled: thinking,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _conversationRepo.create(conversation);
  }

  Future<void> _onDelete(
    DeleteConversation event,
    Emitter<ConversationListState> emit,
  ) async {
    await _conversationRepo.delete(event.id);
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
