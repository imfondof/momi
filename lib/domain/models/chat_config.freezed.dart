// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ChatConfig {
  MimoModelId get model => throw _privateConstructorUsedError;
  bool get thinkingEnabled => throw _privateConstructorUsedError;
  double? get temperature => throw _privateConstructorUsedError;
  int? get maxTokens => throw _privateConstructorUsedError;

  /// Create a copy of ChatConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChatConfigCopyWith<ChatConfig> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatConfigCopyWith<$Res> {
  factory $ChatConfigCopyWith(
    ChatConfig value,
    $Res Function(ChatConfig) then,
  ) = _$ChatConfigCopyWithImpl<$Res, ChatConfig>;
  @useResult
  $Res call({
    MimoModelId model,
    bool thinkingEnabled,
    double? temperature,
    int? maxTokens,
  });
}

/// @nodoc
class _$ChatConfigCopyWithImpl<$Res, $Val extends ChatConfig>
    implements $ChatConfigCopyWith<$Res> {
  _$ChatConfigCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChatConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? model = null,
    Object? thinkingEnabled = null,
    Object? temperature = freezed,
    Object? maxTokens = freezed,
  }) {
    return _then(
      _value.copyWith(
            model: null == model
                ? _value.model
                : model // ignore: cast_nullable_to_non_nullable
                      as MimoModelId,
            thinkingEnabled: null == thinkingEnabled
                ? _value.thinkingEnabled
                : thinkingEnabled // ignore: cast_nullable_to_non_nullable
                      as bool,
            temperature: freezed == temperature
                ? _value.temperature
                : temperature // ignore: cast_nullable_to_non_nullable
                      as double?,
            maxTokens: freezed == maxTokens
                ? _value.maxTokens
                : maxTokens // ignore: cast_nullable_to_non_nullable
                      as int?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChatConfigImplCopyWith<$Res>
    implements $ChatConfigCopyWith<$Res> {
  factory _$$ChatConfigImplCopyWith(
    _$ChatConfigImpl value,
    $Res Function(_$ChatConfigImpl) then,
  ) = __$$ChatConfigImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    MimoModelId model,
    bool thinkingEnabled,
    double? temperature,
    int? maxTokens,
  });
}

/// @nodoc
class __$$ChatConfigImplCopyWithImpl<$Res>
    extends _$ChatConfigCopyWithImpl<$Res, _$ChatConfigImpl>
    implements _$$ChatConfigImplCopyWith<$Res> {
  __$$ChatConfigImplCopyWithImpl(
    _$ChatConfigImpl _value,
    $Res Function(_$ChatConfigImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChatConfig
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? model = null,
    Object? thinkingEnabled = null,
    Object? temperature = freezed,
    Object? maxTokens = freezed,
  }) {
    return _then(
      _$ChatConfigImpl(
        model: null == model
            ? _value.model
            : model // ignore: cast_nullable_to_non_nullable
                  as MimoModelId,
        thinkingEnabled: null == thinkingEnabled
            ? _value.thinkingEnabled
            : thinkingEnabled // ignore: cast_nullable_to_non_nullable
                  as bool,
        temperature: freezed == temperature
            ? _value.temperature
            : temperature // ignore: cast_nullable_to_non_nullable
                  as double?,
        maxTokens: freezed == maxTokens
            ? _value.maxTokens
            : maxTokens // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}

/// @nodoc

class _$ChatConfigImpl implements _ChatConfig {
  const _$ChatConfigImpl({
    this.model = MimoModelId.mimoV2_5Pro,
    this.thinkingEnabled = true,
    this.temperature,
    this.maxTokens,
  });

  @override
  @JsonKey()
  final MimoModelId model;
  @override
  @JsonKey()
  final bool thinkingEnabled;
  @override
  final double? temperature;
  @override
  final int? maxTokens;

  @override
  String toString() {
    return 'ChatConfig(model: $model, thinkingEnabled: $thinkingEnabled, temperature: $temperature, maxTokens: $maxTokens)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatConfigImpl &&
            (identical(other.model, model) || other.model == model) &&
            (identical(other.thinkingEnabled, thinkingEnabled) ||
                other.thinkingEnabled == thinkingEnabled) &&
            (identical(other.temperature, temperature) ||
                other.temperature == temperature) &&
            (identical(other.maxTokens, maxTokens) ||
                other.maxTokens == maxTokens));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, model, thinkingEnabled, temperature, maxTokens);

  /// Create a copy of ChatConfig
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatConfigImplCopyWith<_$ChatConfigImpl> get copyWith =>
      __$$ChatConfigImplCopyWithImpl<_$ChatConfigImpl>(this, _$identity);
}

abstract class _ChatConfig implements ChatConfig {
  const factory _ChatConfig({
    final MimoModelId model,
    final bool thinkingEnabled,
    final double? temperature,
    final int? maxTokens,
  }) = _$ChatConfigImpl;

  @override
  MimoModelId get model;
  @override
  bool get thinkingEnabled;
  @override
  double? get temperature;
  @override
  int? get maxTokens;

  /// Create a copy of ChatConfig
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChatConfigImplCopyWith<_$ChatConfigImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
