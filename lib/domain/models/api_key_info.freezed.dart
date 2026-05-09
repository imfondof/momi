// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_key_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ApiKeyInfo {
  String get key => throw _privateConstructorUsedError;
  ApiFormat get format => throw _privateConstructorUsedError;
  bool get isValidated => throw _privateConstructorUsedError;

  /// Create a copy of ApiKeyInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ApiKeyInfoCopyWith<ApiKeyInfo> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ApiKeyInfoCopyWith<$Res> {
  factory $ApiKeyInfoCopyWith(
    ApiKeyInfo value,
    $Res Function(ApiKeyInfo) then,
  ) = _$ApiKeyInfoCopyWithImpl<$Res, ApiKeyInfo>;
  @useResult
  $Res call({String key, ApiFormat format, bool isValidated});
}

/// @nodoc
class _$ApiKeyInfoCopyWithImpl<$Res, $Val extends ApiKeyInfo>
    implements $ApiKeyInfoCopyWith<$Res> {
  _$ApiKeyInfoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ApiKeyInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? key = null,
    Object? format = null,
    Object? isValidated = null,
  }) {
    return _then(
      _value.copyWith(
            key: null == key
                ? _value.key
                : key // ignore: cast_nullable_to_non_nullable
                      as String,
            format: null == format
                ? _value.format
                : format // ignore: cast_nullable_to_non_nullable
                      as ApiFormat,
            isValidated: null == isValidated
                ? _value.isValidated
                : isValidated // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ApiKeyInfoImplCopyWith<$Res>
    implements $ApiKeyInfoCopyWith<$Res> {
  factory _$$ApiKeyInfoImplCopyWith(
    _$ApiKeyInfoImpl value,
    $Res Function(_$ApiKeyInfoImpl) then,
  ) = __$$ApiKeyInfoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String key, ApiFormat format, bool isValidated});
}

/// @nodoc
class __$$ApiKeyInfoImplCopyWithImpl<$Res>
    extends _$ApiKeyInfoCopyWithImpl<$Res, _$ApiKeyInfoImpl>
    implements _$$ApiKeyInfoImplCopyWith<$Res> {
  __$$ApiKeyInfoImplCopyWithImpl(
    _$ApiKeyInfoImpl _value,
    $Res Function(_$ApiKeyInfoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ApiKeyInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? key = null,
    Object? format = null,
    Object? isValidated = null,
  }) {
    return _then(
      _$ApiKeyInfoImpl(
        key: null == key
            ? _value.key
            : key // ignore: cast_nullable_to_non_nullable
                  as String,
        format: null == format
            ? _value.format
            : format // ignore: cast_nullable_to_non_nullable
                  as ApiFormat,
        isValidated: null == isValidated
            ? _value.isValidated
            : isValidated // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$ApiKeyInfoImpl implements _ApiKeyInfo {
  const _$ApiKeyInfoImpl({
    required this.key,
    this.format = ApiFormat.openai,
    this.isValidated = false,
  });

  @override
  final String key;
  @override
  @JsonKey()
  final ApiFormat format;
  @override
  @JsonKey()
  final bool isValidated;

  @override
  String toString() {
    return 'ApiKeyInfo(key: $key, format: $format, isValidated: $isValidated)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ApiKeyInfoImpl &&
            (identical(other.key, key) || other.key == key) &&
            (identical(other.format, format) || other.format == format) &&
            (identical(other.isValidated, isValidated) ||
                other.isValidated == isValidated));
  }

  @override
  int get hashCode => Object.hash(runtimeType, key, format, isValidated);

  /// Create a copy of ApiKeyInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ApiKeyInfoImplCopyWith<_$ApiKeyInfoImpl> get copyWith =>
      __$$ApiKeyInfoImplCopyWithImpl<_$ApiKeyInfoImpl>(this, _$identity);
}

abstract class _ApiKeyInfo implements ApiKeyInfo {
  const factory _ApiKeyInfo({
    required final String key,
    final ApiFormat format,
    final bool isValidated,
  }) = _$ApiKeyInfoImpl;

  @override
  String get key;
  @override
  ApiFormat get format;
  @override
  bool get isValidated;

  /// Create a copy of ApiKeyInfo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ApiKeyInfoImplCopyWith<_$ApiKeyInfoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
