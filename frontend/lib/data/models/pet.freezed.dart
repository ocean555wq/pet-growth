// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pet.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Pet {

 int get id; String get name; String get type; String? get avatarUrl; String? get breed;@JsonKey(fromJson: parseDateOrNull, toJson: formatDateOrNull) DateTime? get birthDate; String? get note; int get sampleCount; bool get recognizable;@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime get createdAt; int get createdBy; String? get createdByName;
/// Create a copy of Pet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetCopyWith<Pet> get copyWith => _$PetCopyWithImpl<Pet>(this as Pet, _$identity);

  /// Serializes this Pet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Pet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Pet&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl)&&(identical(other.breed, _this.breed) || other.breed == _this.breed)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.sampleCount, _this.sampleCount) || other.sampleCount == _this.sampleCount)&&(identical(other.recognizable, _this.recognizable) || other.recognizable == _this.recognizable)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdByName, _this.createdByName) || other.createdByName == _this.createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Pet;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,_this.avatarUrl,_this.breed,_this.birthDate,_this.note,_this.sampleCount,_this.recognizable,_this.createdAt,_this.createdBy,_this.createdByName);
}

@override
String toString() {
  final _this = this as Pet;
  return 'Pet(id: ${_this.id}, name: ${_this.name}, type: ${_this.type}, avatarUrl: ${_this.avatarUrl}, breed: ${_this.breed}, birthDate: ${_this.birthDate}, note: ${_this.note}, sampleCount: ${_this.sampleCount}, recognizable: ${_this.recognizable}, createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, createdByName: ${_this.createdByName})';
}


}

/// @nodoc
abstract mixin class $PetCopyWith<$Res>  {
  factory $PetCopyWith(Pet value, $Res Function(Pet) _then) = _$PetCopyWithImpl;
@useResult
$Res call({
 int id, String name, String type, String? avatarUrl, String? breed,@JsonKey(fromJson: parseDateOrNull, toJson: formatDateOrNull) DateTime? birthDate, String? note, int sampleCount, bool recognizable,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt, int createdBy, String? createdByName
});




}
/// @nodoc
class _$PetCopyWithImpl<$Res>
    implements $PetCopyWith<$Res> {
  _$PetCopyWithImpl(this._self, this._then);

  final Pet _self;
  final $Res Function(Pet) _then;

/// Create a copy of Pet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? avatarUrl = freezed,Object? breed = freezed,Object? birthDate = freezed,Object? note = freezed,Object? sampleCount = null,Object? recognizable = null,Object? createdAt = null,Object? createdBy = null,Object? createdByName = freezed,}) {
  return _then(Pet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,breed: freezed == breed ? _self.breed : breed // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,sampleCount: null == sampleCount ? _self.sampleCount : sampleCount // ignore: cast_nullable_to_non_nullable
as int,recognizable: null == recognizable ? _self.recognizable : recognizable // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Pet].
extension PetPatterns on Pet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Pet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Pet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Pet value)  $default,){
final _that = this;
switch (_that) {
case _Pet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Pet value)?  $default,){
final _that = this;
switch (_that) {
case _Pet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String type,  String? avatarUrl,  String? breed, @JsonKey(fromJson: parseDateOrNull, toJson: formatDateOrNull)  DateTime? birthDate,  String? note,  int sampleCount,  bool recognizable, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt,  int createdBy,  String? createdByName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Pet() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.avatarUrl,_that.breed,_that.birthDate,_that.note,_that.sampleCount,_that.recognizable,_that.createdAt,_that.createdBy,_that.createdByName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String type,  String? avatarUrl,  String? breed, @JsonKey(fromJson: parseDateOrNull, toJson: formatDateOrNull)  DateTime? birthDate,  String? note,  int sampleCount,  bool recognizable, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt,  int createdBy,  String? createdByName)  $default,) {final _that = this;
switch (_that) {
case _Pet():
return $default(_that.id,_that.name,_that.type,_that.avatarUrl,_that.breed,_that.birthDate,_that.note,_that.sampleCount,_that.recognizable,_that.createdAt,_that.createdBy,_that.createdByName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String type,  String? avatarUrl,  String? breed, @JsonKey(fromJson: parseDateOrNull, toJson: formatDateOrNull)  DateTime? birthDate,  String? note,  int sampleCount,  bool recognizable, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt,  int createdBy,  String? createdByName)?  $default,) {final _that = this;
switch (_that) {
case _Pet() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.avatarUrl,_that.breed,_that.birthDate,_that.note,_that.sampleCount,_that.recognizable,_that.createdAt,_that.createdBy,_that.createdByName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Pet implements Pet {
  const _Pet({required this.id, required this.name, required this.type, this.avatarUrl, this.breed, @JsonKey(fromJson: parseDateOrNull, toJson: formatDateOrNull) this.birthDate, this.note, required this.sampleCount, required this.recognizable, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime) required this.createdAt, required this.createdBy, this.createdByName});
  factory _Pet.fromJson(Map<String, dynamic> json) => _$PetFromJson(json);

@override final  int id;
@override final  String name;
@override final  String type;
@override final  String? avatarUrl;
@override final  String? breed;
@override@JsonKey(fromJson: parseDateOrNull, toJson: formatDateOrNull) final  DateTime? birthDate;
@override final  String? note;
@override final  int sampleCount;
@override final  bool recognizable;
@override@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) final  DateTime createdAt;
@override final  int createdBy;
@override final  String? createdByName;

/// Create a copy of Pet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetCopyWith<_Pet> get copyWith => __$PetCopyWithImpl<_Pet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Pet&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.breed, breed) || other.breed == breed)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.note, note) || other.note == note)&&(identical(other.sampleCount, sampleCount) || other.sampleCount == sampleCount)&&(identical(other.recognizable, recognizable) || other.recognizable == recognizable)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type,avatarUrl,breed,birthDate,note,sampleCount,recognizable,createdAt,createdBy,createdByName);
}

@override
String toString() {
    return 'Pet(id: $id, name: $name, type: $type, avatarUrl: $avatarUrl, breed: $breed, birthDate: $birthDate, note: $note, sampleCount: $sampleCount, recognizable: $recognizable, createdAt: $createdAt, createdBy: $createdBy, createdByName: $createdByName)';
}


}

/// @nodoc
abstract mixin class _$PetCopyWith<$Res> implements $PetCopyWith<$Res> {
  factory _$PetCopyWith(_Pet value, $Res Function(_Pet) _then) = __$PetCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String type, String? avatarUrl, String? breed,@JsonKey(fromJson: parseDateOrNull, toJson: formatDateOrNull) DateTime? birthDate, String? note, int sampleCount, bool recognizable,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt, int createdBy, String? createdByName
});




}
/// @nodoc
class __$PetCopyWithImpl<$Res>
    implements _$PetCopyWith<$Res> {
  __$PetCopyWithImpl(this._self, this._then);

  final _Pet _self;
  final $Res Function(_Pet) _then;

/// Create a copy of Pet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? avatarUrl = freezed,Object? breed = freezed,Object? birthDate = freezed,Object? note = freezed,Object? sampleCount = null,Object? recognizable = null,Object? createdAt = null,Object? createdBy = null,Object? createdByName = freezed,}) {
  return _then(_Pet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,breed: freezed == breed ? _self.breed : breed // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,sampleCount: null == sampleCount ? _self.sampleCount : sampleCount // ignore: cast_nullable_to_non_nullable
as int,recognizable: null == recognizable ? _self.recognizable : recognizable // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdByName: freezed == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PetSample {

 int get id; int get petId; int get photoId; String get url; String? get thumbUrl;@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime get createdAt; int get createdBy; String get createdByName;
/// Create a copy of PetSample
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PetSampleCopyWith<PetSample> get copyWith => _$PetSampleCopyWithImpl<PetSample>(this as PetSample, _$identity);

  /// Serializes this PetSample to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PetSample;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PetSample&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.petId, _this.petId) || other.petId == _this.petId)&&(identical(other.photoId, _this.photoId) || other.photoId == _this.photoId)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdByName, _this.createdByName) || other.createdByName == _this.createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PetSample;
  return Object.hash(runtimeType,_this.id,_this.petId,_this.photoId,_this.url,_this.thumbUrl,_this.createdAt,_this.createdBy,_this.createdByName);
}

@override
String toString() {
  final _this = this as PetSample;
  return 'PetSample(id: ${_this.id}, petId: ${_this.petId}, photoId: ${_this.photoId}, url: ${_this.url}, thumbUrl: ${_this.thumbUrl}, createdAt: ${_this.createdAt}, createdBy: ${_this.createdBy}, createdByName: ${_this.createdByName})';
}


}

/// @nodoc
abstract mixin class $PetSampleCopyWith<$Res>  {
  factory $PetSampleCopyWith(PetSample value, $Res Function(PetSample) _then) = _$PetSampleCopyWithImpl;
@useResult
$Res call({
 int id, int petId, int photoId, String url, String? thumbUrl,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt, int createdBy, String createdByName
});




}
/// @nodoc
class _$PetSampleCopyWithImpl<$Res>
    implements $PetSampleCopyWith<$Res> {
  _$PetSampleCopyWithImpl(this._self, this._then);

  final PetSample _self;
  final $Res Function(PetSample) _then;

/// Create a copy of PetSample
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? petId = null,Object? photoId = null,Object? url = null,Object? thumbUrl = freezed,Object? createdAt = null,Object? createdBy = null,Object? createdByName = null,}) {
  return _then(PetSample(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as int,photoId: null == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as int,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdByName: null == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PetSample].
extension PetSamplePatterns on PetSample {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PetSample value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PetSample() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PetSample value)  $default,){
final _that = this;
switch (_that) {
case _PetSample():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PetSample value)?  $default,){
final _that = this;
switch (_that) {
case _PetSample() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int petId,  int photoId,  String url,  String? thumbUrl, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt,  int createdBy,  String createdByName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PetSample() when $default != null:
return $default(_that.id,_that.petId,_that.photoId,_that.url,_that.thumbUrl,_that.createdAt,_that.createdBy,_that.createdByName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int petId,  int photoId,  String url,  String? thumbUrl, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt,  int createdBy,  String createdByName)  $default,) {final _that = this;
switch (_that) {
case _PetSample():
return $default(_that.id,_that.petId,_that.photoId,_that.url,_that.thumbUrl,_that.createdAt,_that.createdBy,_that.createdByName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int petId,  int photoId,  String url,  String? thumbUrl, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt,  int createdBy,  String createdByName)?  $default,) {final _that = this;
switch (_that) {
case _PetSample() when $default != null:
return $default(_that.id,_that.petId,_that.photoId,_that.url,_that.thumbUrl,_that.createdAt,_that.createdBy,_that.createdByName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PetSample implements PetSample {
  const _PetSample({required this.id, required this.petId, required this.photoId, required this.url, this.thumbUrl, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime) required this.createdAt, required this.createdBy, required this.createdByName});
  factory _PetSample.fromJson(Map<String, dynamic> json) => _$PetSampleFromJson(json);

@override final  int id;
@override final  int petId;
@override final  int photoId;
@override final  String url;
@override final  String? thumbUrl;
@override@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) final  DateTime createdAt;
@override final  int createdBy;
@override final  String createdByName;

/// Create a copy of PetSample
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PetSampleCopyWith<_PetSample> get copyWith => __$PetSampleCopyWithImpl<_PetSample>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PetSampleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PetSample&&(identical(other.id, id) || other.id == id)&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.photoId, photoId) || other.photoId == photoId)&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,petId,photoId,url,thumbUrl,createdAt,createdBy,createdByName);
}

@override
String toString() {
    return 'PetSample(id: $id, petId: $petId, photoId: $photoId, url: $url, thumbUrl: $thumbUrl, createdAt: $createdAt, createdBy: $createdBy, createdByName: $createdByName)';
}


}

/// @nodoc
abstract mixin class _$PetSampleCopyWith<$Res> implements $PetSampleCopyWith<$Res> {
  factory _$PetSampleCopyWith(_PetSample value, $Res Function(_PetSample) _then) = __$PetSampleCopyWithImpl;
@override @useResult
$Res call({
 int id, int petId, int photoId, String url, String? thumbUrl,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt, int createdBy, String createdByName
});




}
/// @nodoc
class __$PetSampleCopyWithImpl<$Res>
    implements _$PetSampleCopyWith<$Res> {
  __$PetSampleCopyWithImpl(this._self, this._then);

  final _PetSample _self;
  final $Res Function(_PetSample) _then;

/// Create a copy of PetSample
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? petId = null,Object? photoId = null,Object? url = null,Object? thumbUrl = freezed,Object? createdAt = null,Object? createdBy = null,Object? createdByName = null,}) {
  return _then(_PetSample(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as int,photoId: null == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as int,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdByName: null == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SamplePage {

 List<PetSample> get list; int get total; int get page; int get size; int get sampleMinCount; String get modelVersion;
/// Create a copy of SamplePage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SamplePageCopyWith<SamplePage> get copyWith => _$SamplePageCopyWithImpl<SamplePage>(this as SamplePage, _$identity);

  /// Serializes this SamplePage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SamplePage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SamplePage&&const DeepCollectionEquality().equals(other.list, _this.list)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.sampleMinCount, _this.sampleMinCount) || other.sampleMinCount == _this.sampleMinCount)&&(identical(other.modelVersion, _this.modelVersion) || other.modelVersion == _this.modelVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SamplePage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.list),_this.total,_this.page,_this.size,_this.sampleMinCount,_this.modelVersion);
}

@override
String toString() {
  final _this = this as SamplePage;
  return 'SamplePage(list: ${_this.list}, total: ${_this.total}, page: ${_this.page}, size: ${_this.size}, sampleMinCount: ${_this.sampleMinCount}, modelVersion: ${_this.modelVersion})';
}


}

/// @nodoc
abstract mixin class $SamplePageCopyWith<$Res>  {
  factory $SamplePageCopyWith(SamplePage value, $Res Function(SamplePage) _then) = _$SamplePageCopyWithImpl;
@useResult
$Res call({
 List<PetSample> list, int total, int page, int size, int sampleMinCount, String modelVersion
});




}
/// @nodoc
class _$SamplePageCopyWithImpl<$Res>
    implements $SamplePageCopyWith<$Res> {
  _$SamplePageCopyWithImpl(this._self, this._then);

  final SamplePage _self;
  final $Res Function(SamplePage) _then;

/// Create a copy of SamplePage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? list = null,Object? total = null,Object? page = null,Object? size = null,Object? sampleMinCount = null,Object? modelVersion = null,}) {
  return _then(SamplePage(
list: null == list ? _self.list : list // ignore: cast_nullable_to_non_nullable
as List<PetSample>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,sampleMinCount: null == sampleMinCount ? _self.sampleMinCount : sampleMinCount // ignore: cast_nullable_to_non_nullable
as int,modelVersion: null == modelVersion ? _self.modelVersion : modelVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SamplePage].
extension SamplePagePatterns on SamplePage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SamplePage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SamplePage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SamplePage value)  $default,){
final _that = this;
switch (_that) {
case _SamplePage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SamplePage value)?  $default,){
final _that = this;
switch (_that) {
case _SamplePage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PetSample> list,  int total,  int page,  int size,  int sampleMinCount,  String modelVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SamplePage() when $default != null:
return $default(_that.list,_that.total,_that.page,_that.size,_that.sampleMinCount,_that.modelVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PetSample> list,  int total,  int page,  int size,  int sampleMinCount,  String modelVersion)  $default,) {final _that = this;
switch (_that) {
case _SamplePage():
return $default(_that.list,_that.total,_that.page,_that.size,_that.sampleMinCount,_that.modelVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PetSample> list,  int total,  int page,  int size,  int sampleMinCount,  String modelVersion)?  $default,) {final _that = this;
switch (_that) {
case _SamplePage() when $default != null:
return $default(_that.list,_that.total,_that.page,_that.size,_that.sampleMinCount,_that.modelVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SamplePage implements SamplePage {
  const _SamplePage({required  List<PetSample> list, required this.total, required this.page, required this.size, required this.sampleMinCount, required this.modelVersion}): _list = list;
  factory _SamplePage.fromJson(Map<String, dynamic> json) => _$SamplePageFromJson(json);

 final  List<PetSample> _list;
@override List<PetSample> get list {
  if (_list is EqualUnmodifiableListView) return _list;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_list);
}

@override final  int total;
@override final  int page;
@override final  int size;
@override final  int sampleMinCount;
@override final  String modelVersion;

/// Create a copy of SamplePage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SamplePageCopyWith<_SamplePage> get copyWith => __$SamplePageCopyWithImpl<_SamplePage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SamplePageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SamplePage&&const DeepCollectionEquality().equals(other.list, _list)&&(identical(other.total, total) || other.total == total)&&(identical(other.page, page) || other.page == page)&&(identical(other.size, size) || other.size == size)&&(identical(other.sampleMinCount, sampleMinCount) || other.sampleMinCount == sampleMinCount)&&(identical(other.modelVersion, modelVersion) || other.modelVersion == modelVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_list),total,page,size,sampleMinCount,modelVersion);
}

@override
String toString() {
    return 'SamplePage(list: $list, total: $total, page: $page, size: $size, sampleMinCount: $sampleMinCount, modelVersion: $modelVersion)';
}


}

/// @nodoc
abstract mixin class _$SamplePageCopyWith<$Res> implements $SamplePageCopyWith<$Res> {
  factory _$SamplePageCopyWith(_SamplePage value, $Res Function(_SamplePage) _then) = __$SamplePageCopyWithImpl;
@override @useResult
$Res call({
 List<PetSample> list, int total, int page, int size, int sampleMinCount, String modelVersion
});




}
/// @nodoc
class __$SamplePageCopyWithImpl<$Res>
    implements _$SamplePageCopyWith<$Res> {
  __$SamplePageCopyWithImpl(this._self, this._then);

  final _SamplePage _self;
  final $Res Function(_SamplePage) _then;

/// Create a copy of SamplePage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? list = null,Object? total = null,Object? page = null,Object? size = null,Object? sampleMinCount = null,Object? modelVersion = null,}) {
  return _then(_SamplePage(
list: null == list ? _self._list : list // ignore: cast_nullable_to_non_nullable
as List<PetSample>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,sampleMinCount: null == sampleMinCount ? _self.sampleMinCount : sampleMinCount // ignore: cast_nullable_to_non_nullable
as int,modelVersion: null == modelVersion ? _self.modelVersion : modelVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
