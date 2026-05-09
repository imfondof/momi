import 'package:momi/domain/models/conversation.dart';

sealed class ConversationListEvent {}

class LoadConversations extends ConversationListEvent {}

class ConversationsUpdated extends ConversationListEvent {
  ConversationsUpdated(this.conversations);
  final List<Conversation> conversations;
}

class CreateConversation extends ConversationListEvent {}

class DeleteConversation extends ConversationListEvent {
  DeleteConversation(this.id);
  final String id;
}
