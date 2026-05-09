import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:momi/core/constants/model_constants.dart';

part 'chat_config.freezed.dart';

@freezed
class ChatConfig with _$ChatConfig {
  const factory ChatConfig({
    @Default(MimoModelId.mimoV2_5Pro) MimoModelId model,
    @Default(true) bool thinkingEnabled,
    double? temperature,
    int? maxTokens,
  }) = _ChatConfig;
}
