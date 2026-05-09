import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:momi/domain/models/chat_config.dart';
import 'package:momi/domain/models/message.dart';

part 'chat_state.freezed.dart';

@freezed
class ChatState with _$ChatState {
  const factory ChatState.initial() = _Initial;
  const factory ChatState.loading() = _Loading;
  const factory ChatState.loaded({
    required List<Message> messages,
    @Default(false) bool isGenerating,
    @Default('') String streamingContent,
    @Default('') String streamingReasoning,
    required ChatConfig config,
  }) = _Loaded;
  const factory ChatState.error(String message) = _Error;
}
