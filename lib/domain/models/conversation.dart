import 'package:freezed_annotation/freezed_annotation.dart';

part 'conversation.freezed.dart';

@freezed
class Conversation with _$Conversation {
  const factory Conversation({
    required String id,
    @Default('新对话') String title,
    required String modelId,
    @Default(true) bool thinkingEnabled,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Conversation;
}
