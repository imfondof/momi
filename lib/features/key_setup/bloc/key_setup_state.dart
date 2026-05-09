import 'package:freezed_annotation/freezed_annotation.dart';

part 'key_setup_state.freezed.dart';

@freezed
class KeySetupState with _$KeySetupState {
  const factory KeySetupState.initial() = _Initial;
  const factory KeySetupState.validating() = _Validating;
  const factory KeySetupState.valid() = _Valid;
  const factory KeySetupState.invalid(String message) = _Invalid;
  const factory KeySetupState.hasExistingKey() = _HasExistingKey;
}
