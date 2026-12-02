// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recognize_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecognizeConfig {

 String get modelVersion; int get sampleMinCount; double get threshold; double get diffThreshold; int get candidateLimit;
/// Create a copy of RecognizeConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecognizeConfigCopyWith<RecognizeConfig> get copyWith => _$RecognizeConfigCopyWithImpl<RecognizeConfig>(this as RecognizeConfig, _$identity);

  /// Serializes this RecognizeConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecognizeConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecognizeConfig&&(identical(other.modelVersion, _this.modelVersion) || other.modelVersion == _this.modelVersion)&&(identical(other.sampleMinCount, _this.sampleMinCount) || other.sampleMinCount == _this.sampleMinCount)&&(identical(other.threshold, _this.threshold) || other.threshold == _this.threshold)&&(identical(other.diffThreshold, _this.diffThreshold) || other.diffThreshold == _this.diffThreshold)&&(identical(other.candidateLimit, _this.candidateLimit) || other.candidateLimit == _this.candidateLimit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecognizeConfig;
  return Object.hash(runtimeType,_this.modelVersion,_this.sampleMinCount,_this.threshold,_this.diffThreshold,_this.candidateLimit);
}

@override
String toString() {
  final _this = this as RecognizeConfig;
  return 'RecognizeConfig(modelVersion: ${_this.modelVersion}, sampleMinCount: ${_this.sampleMinCount}, threshold: ${_this.threshold}, diffThreshold: ${_this.diffThreshold}, candidateLimit: ${_this.candidateLimit})';
}


}

/// @nodoc
abstract mixin class $RecognizeConfigCopyWith<$Res>  {
  factory $RecognizeConfigCopyWith(RecognizeConfig value, $Res Function(RecognizeConfig) _then) = _$RecognizeConfigCopyWithImpl;
@useResult
$Res call({
 String modelVersion, int sampleMinCount, double threshold, double diffThreshold, int candidateLimit
});




}
/// @nodoc
class _$RecognizeConfigCopyWithImpl<$Res>
    implements $RecognizeConfigCopyWith<$Res> {
  _$RecognizeConfigCopyWithImpl(this._self, this._then);

  final RecognizeConfig _self;
  final $Res Function(RecognizeConfig) _then;

/// Create a copy of RecognizeConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? modelVersion = null,Object? sampleMinCount = null,Object? threshold = null,Object? diffThreshold = null,Object? candidateLimit = null,}) {
  return _then(RecognizeConfig(
modelVersion: null == modelVersion ? _self.modelVersion : modelVersion // ignore: cast_nullable_to_non_nullable
as String,sampleMinCount: null == sampleMinCount ? _self.sampleMinCount : sampleMinCount // ignore: cast_nullable_to_non_nullable
as int,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as double,diffThreshold: null == diffThreshold ? _self.diffThreshold : diffThreshold // ignore: cast_nullable_to_non_nullable
as double,candidateLimit: null == candidateLimit ? _self.candidateLimit : candidateLimit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [RecognizeConfig].
extension RecognizeConfigPatterns on RecognizeConfig {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecognizeConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecognizeConfig() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecognizeConfig value)  $default,){
final _that = this;
switch (_that) {
case _RecognizeConfig():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecognizeConfig value)?  $default,){
final _that = this;
switch (_that) {
case _RecognizeConfig() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String modelVersion,  int sampleMinCount,  double threshold,  double diffThreshold,  int candidateLimit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecognizeConfig() when $default != null:
return $default(_that.modelVersion,_that.sampleMinCount,_that.threshold,_that.diffThreshold,_that.candidateLimit);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String modelVersion,  int sampleMinCount,  double threshold,  double diffThreshold,  int candidateLimit)  $default,) {final _that = this;
switch (_that) {
case _RecognizeConfig():
return $default(_that.modelVersion,_that.sampleMinCount,_that.threshold,_that.diffThreshold,_that.candidateLimit);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String modelVersion,  int sampleMinCount,  double threshold,  double diffThreshold,  int candidateLimit)?  $default,) {final _that = this;
switch (_that) {
case _RecognizeConfig() when $default != null:
return $default(_that.modelVersion,_that.sampleMinCount,_that.threshold,_that.diffThreshold,_that.candidateLimit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecognizeConfig implements RecognizeConfig {
  const _RecognizeConfig({required this.modelVersion, required this.sampleMinCount, required this.threshold, required this.diffThreshold, required this.candidateLimit});
  factory _RecognizeConfig.fromJson(Map<String, dynamic> json) => _$RecognizeConfigFromJson(json);

@override final  String modelVersion;
@override final  int sampleMinCount;
@override final  double threshold;
@override final  double diffThreshold;
@override final  int candidateLimit;

/// Create a copy of RecognizeConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecognizeConfigCopyWith<_RecognizeConfig> get copyWith => __$RecognizeConfigCopyWithImpl<_RecognizeConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecognizeConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecognizeConfig&&(identical(other.modelVersion, modelVersion) || other.modelVersion == modelVersion)&&(identical(other.sampleMinCount, sampleMinCount) || other.sampleMinCount == sampleMinCount)&&(identical(other.threshold, threshold) || other.threshold == threshold)&&(identical(other.diffThreshold, diffThreshold) || other.diffThreshold == diffThreshold)&&(identical(other.candidateLimit, candidateLimit) || other.candidateLimit == candidateLimit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,modelVersion,sampleMinCount,threshold,diffThreshold,candidateLimit);
}

@override
String toString() {
    return 'RecognizeConfig(modelVersion: $modelVersion, sampleMinCount: $sampleMinCount, threshold: $threshold, diffThreshold: $diffThreshold, candidateLimit: $candidateLimit)';
}


}

/// @nodoc
abstract mixin class _$RecognizeConfigCopyWith<$Res> implements $RecognizeConfigCopyWith<$Res> {
  factory _$RecognizeConfigCopyWith(_RecognizeConfig value, $Res Function(_RecognizeConfig) _then) = __$RecognizeConfigCopyWithImpl;
@override @useResult
$Res call({
 String modelVersion, int sampleMinCount, double threshold, double diffThreshold, int candidateLimit
});




}
/// @nodoc
class __$RecognizeConfigCopyWithImpl<$Res>
    implements _$RecognizeConfigCopyWith<$Res> {
  __$RecognizeConfigCopyWithImpl(this._self, this._then);

  final _RecognizeConfig _self;
  final $Res Function(_RecognizeConfig) _then;

/// Create a copy of RecognizeConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? modelVersion = null,Object? sampleMinCount = null,Object? threshold = null,Object? diffThreshold = null,Object? candidateLimit = null,}) {
  return _then(_RecognizeConfig(
modelVersion: null == modelVersion ? _self.modelVersion : modelVersion // ignore: cast_nullable_to_non_nullable
as String,sampleMinCount: null == sampleMinCount ? _self.sampleMinCount : sampleMinCount // ignore: cast_nullable_to_non_nullable
as int,threshold: null == threshold ? _self.threshold : threshold // ignore: cast_nullable_to_non_nullable
as double,diffThreshold: null == diffThreshold ? _self.diffThreshold : diffThreshold // ignore: cast_nullable_to_non_nullable
as double,candidateLimit: null == candidateLimit ? _self.candidateLimit : candidateLimit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
