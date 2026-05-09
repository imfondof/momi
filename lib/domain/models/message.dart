import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:momi/domain/enums/message_role.dart';

part 'message.freezed.dart';

@freezed
class Message with _$Message {
  const factory Message({
    required String id,
    required String conversationId,
    required MessageRole role,
    required String content,
    String? reasoningContent,
    required DateTime createdAt,
    int? promptTokens,
    int? completionTokens,
    int? reasoningTokens,
  }) = _Message;
}
