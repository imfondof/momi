import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:momi/domain/models/conversation.dart';

part 'conversation_list_state.freezed.dart';

@freezed
class ConversationListState with _$ConversationListState {
  const factory ConversationListState.initial() = _Initial;
  const factory ConversationListState.loading() = _Loading;
  const factory ConversationListState.loaded(List<Conversation> conversations) = _Loaded;
  const factory ConversationListState.error(String message) = _Error;
}
