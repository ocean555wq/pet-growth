// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'diary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Diary {

 int get id; int get petId; String get content; bool? get truncated; int get createdBy; String get createdByName; bool get createdByActive;@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime get createdAt;@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime get updatedAt;
/// Create a copy of Diary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryCopyWith<Diary> get copyWith => _$DiaryCopyWithImpl<Diary>(this as Diary, _$identity);

  /// Serializes this Diary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Diary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Diary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.petId, _this.petId) || other.petId == _this.petId)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.truncated, _this.truncated) || other.truncated == _this.truncated)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdByName, _this.createdByName) || other.createdByName == _this.createdByName)&&(identical(other.createdByActive, _this.createdByActive) || other.createdByActive == _this.createdByActive)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Diary;
  return Object.hash(runtimeType,_this.id,_this.petId,_this.content,_this.truncated,_this.createdBy,_this.createdByName,_this.createdByActive,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Diary;
  return 'Diary(id: ${_this.id}, petId: ${_this.petId}, content: ${_this.content}, truncated: ${_this.truncated}, createdBy: ${_this.createdBy}, createdByName: ${_this.createdByName}, createdByActive: ${_this.createdByActive}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $DiaryCopyWith<$Res>  {
  factory $DiaryCopyWith(Diary value, $Res Function(Diary) _then) = _$DiaryCopyWithImpl;
@useResult
$Res call({
 int id, int petId, String content, bool? truncated, int createdBy, String createdByName, bool createdByActive,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime updatedAt
});




}
/// @nodoc
class _$DiaryCopyWithImpl<$Res>
    implements $DiaryCopyWith<$Res> {
  _$DiaryCopyWithImpl(this._self, this._then);

  final Diary _self;
  final $Res Function(Diary) _then;

/// Create a copy of Diary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? petId = null,Object? content = null,Object? truncated = freezed,Object? createdBy = null,Object? createdByName = null,Object? createdByActive = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(Diary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as int,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,truncated: freezed == truncated ? _self.truncated : truncated // ignore: cast_nullable_to_non_nullable
as bool?,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdByName: null == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String,createdByActive: null == createdByActive ? _self.createdByActive : createdByActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Diary].
extension DiaryPatterns on Diary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Diary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Diary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Diary value)  $default,){
final _that = this;
switch (_that) {
case _Diary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Diary value)?  $default,){
final _that = this;
switch (_that) {
case _Diary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int petId,  String content,  bool? truncated,  int createdBy,  String createdByName,  bool createdByActive, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Diary() when $default != null:
return $default(_that.id,_that.petId,_that.content,_that.truncated,_that.createdBy,_that.createdByName,_that.createdByActive,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int petId,  String content,  bool? truncated,  int createdBy,  String createdByName,  bool createdByActive, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Diary():
return $default(_that.id,_that.petId,_that.content,_that.truncated,_that.createdBy,_that.createdByName,_that.createdByActive,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int petId,  String content,  bool? truncated,  int createdBy,  String createdByName,  bool createdByActive, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Diary() when $default != null:
return $default(_that.id,_that.petId,_that.content,_that.truncated,_that.createdBy,_that.createdByName,_that.createdByActive,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Diary implements Diary {
  const _Diary({required this.id, required this.petId, required this.content, this.truncated, required this.createdBy, required this.createdByName, required this.createdByActive, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime) required this.createdAt, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime) required this.updatedAt});
  factory _Diary.fromJson(Map<String, dynamic> json) => _$DiaryFromJson(json);

@override final  int id;
@override final  int petId;
@override final  String content;
@override final  bool? truncated;
@override final  int createdBy;
@override final  String createdByName;
@override final  bool createdByActive;
@override@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) final  DateTime createdAt;
@override@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) final  DateTime updatedAt;

/// Create a copy of Diary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryCopyWith<_Diary> get copyWith => __$DiaryCopyWithImpl<_Diary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Diary&&(identical(other.id, id) || other.id == id)&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.content, content) || other.content == content)&&(identical(other.truncated, truncated) || other.truncated == truncated)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.createdByActive, createdByActive) || other.createdByActive == createdByActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,petId,content,truncated,createdBy,createdByName,createdByActive,createdAt,updatedAt);
}

@override
String toString() {
    return 'Diary(id: $id, petId: $petId, content: $content, truncated: $truncated, createdBy: $createdBy, createdByName: $createdByName, createdByActive: $createdByActive, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DiaryCopyWith<$Res> implements $DiaryCopyWith<$Res> {
  factory _$DiaryCopyWith(_Diary value, $Res Function(_Diary) _then) = __$DiaryCopyWithImpl;
@override @useResult
$Res call({
 int id, int petId, String content, bool? truncated, int createdBy, String createdByName, bool createdByActive,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime updatedAt
});




}
/// @nodoc
class __$DiaryCopyWithImpl<$Res>
    implements _$DiaryCopyWith<$Res> {
  __$DiaryCopyWithImpl(this._self, this._then);

  final _Diary _self;
  final $Res Function(_Diary) _then;

/// Create a copy of Diary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? petId = null,Object? content = null,Object? truncated = freezed,Object? createdBy = null,Object? createdByName = null,Object? createdByActive = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Diary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as int,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,truncated: freezed == truncated ? _self.truncated : truncated // ignore: cast_nullable_to_non_nullable
as bool?,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdByName: null == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String,createdByActive: null == createdByActive ? _self.createdByActive : createdByActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$DiaryPage {

 List<Diary> get list; int get total; int get page; int get size;
/// Create a copy of DiaryPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiaryPageCopyWith<DiaryPage> get copyWith => _$DiaryPageCopyWithImpl<DiaryPage>(this as DiaryPage, _$identity);

  /// Serializes this DiaryPage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiaryPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiaryPage&&const DeepCollectionEquality().equals(other.list, _this.list)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.size, _this.size) || other.size == _this.size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiaryPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.list),_this.total,_this.page,_this.size);
}

@override
String toString() {
  final _this = this as DiaryPage;
  return 'DiaryPage(list: ${_this.list}, total: ${_this.total}, page: ${_this.page}, size: ${_this.size})';
}


}

/// @nodoc
abstract mixin class $DiaryPageCopyWith<$Res>  {
  factory $DiaryPageCopyWith(DiaryPage value, $Res Function(DiaryPage) _then) = _$DiaryPageCopyWithImpl;
@useResult
$Res call({
 List<Diary> list, int total, int page, int size
});




}
/// @nodoc
class _$DiaryPageCopyWithImpl<$Res>
    implements $DiaryPageCopyWith<$Res> {
  _$DiaryPageCopyWithImpl(this._self, this._then);

  final DiaryPage _self;
  final $Res Function(DiaryPage) _then;

/// Create a copy of DiaryPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? list = null,Object? total = null,Object? page = null,Object? size = null,}) {
  return _then(DiaryPage(
list: null == list ? _self.list : list // ignore: cast_nullable_to_non_nullable
as List<Diary>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DiaryPage].
extension DiaryPagePatterns on DiaryPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiaryPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiaryPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiaryPage value)  $default,){
final _that = this;
switch (_that) {
case _DiaryPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiaryPage value)?  $default,){
final _that = this;
switch (_that) {
case _DiaryPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Diary> list,  int total,  int page,  int size)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiaryPage() when $default != null:
return $default(_that.list,_that.total,_that.page,_that.size);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Diary> list,  int total,  int page,  int size)  $default,) {final _that = this;
switch (_that) {
case _DiaryPage():
return $default(_that.list,_that.total,_that.page,_that.size);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Diary> list,  int total,  int page,  int size)?  $default,) {final _that = this;
switch (_that) {
case _DiaryPage() when $default != null:
return $default(_that.list,_that.total,_that.page,_that.size);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiaryPage implements DiaryPage {
  const _DiaryPage({required  List<Diary> list, required this.total, required this.page, required this.size}): _list = list;
  factory _DiaryPage.fromJson(Map<String, dynamic> json) => _$DiaryPageFromJson(json);

 final  List<Diary> _list;
@override List<Diary> get list {
  if (_list is EqualUnmodifiableListView) return _list;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_list);
}

@override final  int total;
@override final  int page;
@override final  int size;

/// Create a copy of DiaryPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiaryPageCopyWith<_DiaryPage> get copyWith => __$DiaryPageCopyWithImpl<_DiaryPage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiaryPageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiaryPage&&const DeepCollectionEquality().equals(other.list, _list)&&(identical(other.total, total) || other.total == total)&&(identical(other.page, page) || other.page == page)&&(identical(other.size, size) || other.size == size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_list),total,page,size);
}

@override
String toString() {
    return 'DiaryPage(list: $list, total: $total, page: $page, size: $size)';
}


}

/// @nodoc
abstract mixin class _$DiaryPageCopyWith<$Res> implements $DiaryPageCopyWith<$Res> {
  factory _$DiaryPageCopyWith(_DiaryPage value, $Res Function(_DiaryPage) _then) = __$DiaryPageCopyWithImpl;
@override @useResult
$Res call({
 List<Diary> list, int total, int page, int size
});




}
/// @nodoc
class __$DiaryPageCopyWithImpl<$Res>
    implements _$DiaryPageCopyWith<$Res> {
  __$DiaryPageCopyWithImpl(this._self, this._then);

  final _DiaryPage _self;
  final $Res Function(_DiaryPage) _then;

/// Create a copy of DiaryPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? list = null,Object? total = null,Object? page = null,Object? size = null,}) {
  return _then(_DiaryPage(
list: null == list ? _self._list : list // ignore: cast_nullable_to_non_nullable
as List<Diary>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
