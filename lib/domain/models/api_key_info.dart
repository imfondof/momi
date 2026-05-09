import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:momi/domain/enums/api_format.dart';

part 'api_key_info.freezed.dart';

@freezed
class ApiKeyInfo with _$ApiKeyInfo {
  const factory ApiKeyInfo({
    required String key,
    @Default(ApiFormat.openai) ApiFormat format,
    @Default(false) bool isValidated,
  }) = _ApiKeyInfo;
}
