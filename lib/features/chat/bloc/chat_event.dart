sealed class ChatEvent {}

class LoadMessages extends ChatEvent {}

class SendMessage extends ChatEvent {
  SendMessage(this.content);
  final String content;
}

class StopGeneration extends ChatEvent {}

class ToggleThinking extends ChatEvent {}

class ChangeModel extends ChatEvent {
  ChangeModel(this.modelId);
  final String modelId;
}
