// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Photo {

 int get id; int get petId; String? get petName; String get url; String? get thumbUrl;@JsonKey(fromJson: parseDate, toJson: formatDate) DateTime get shotDate; String? get description; String get mimeType; int get sizeBytes; int? get width; int? get height; bool get isSample; int get createdBy; String get createdByName; bool get createdByActive;@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime get createdAt;
/// Create a copy of Photo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoCopyWith<Photo> get copyWith => _$PhotoCopyWithImpl<Photo>(this as Photo, _$identity);

  /// Serializes this Photo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Photo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Photo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.petId, _this.petId) || other.petId == _this.petId)&&(identical(other.petName, _this.petName) || other.petName == _this.petName)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl)&&(identical(other.shotDate, _this.shotDate) || other.shotDate == _this.shotDate)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.isSample, _this.isSample) || other.isSample == _this.isSample)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdByName, _this.createdByName) || other.createdByName == _this.createdByName)&&(identical(other.createdByActive, _this.createdByActive) || other.createdByActive == _this.createdByActive)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Photo;
  return Object.hash(runtimeType,_this.id,_this.petId,_this.petName,_this.url,_this.thumbUrl,_this.shotDate,_this.description,_this.mimeType,_this.sizeBytes,_this.width,_this.height,_this.isSample,_this.createdBy,_this.createdByName,_this.createdByActive,_this.createdAt);
}

@override
String toString() {
  final _this = this as Photo;
  return 'Photo(id: ${_this.id}, petId: ${_this.petId}, petName: ${_this.petName}, url: ${_this.url}, thumbUrl: ${_this.thumbUrl}, shotDate: ${_this.shotDate}, description: ${_this.description}, mimeType: ${_this.mimeType}, sizeBytes: ${_this.sizeBytes}, width: ${_this.width}, height: ${_this.height}, isSample: ${_this.isSample}, createdBy: ${_this.createdBy}, createdByName: ${_this.createdByName}, createdByActive: ${_this.createdByActive}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PhotoCopyWith<$Res>  {
  factory $PhotoCopyWith(Photo value, $Res Function(Photo) _then) = _$PhotoCopyWithImpl;
@useResult
$Res call({
 int id, int petId, String? petName, String url, String? thumbUrl,@JsonKey(fromJson: parseDate, toJson: formatDate) DateTime shotDate, String? description, String mimeType, int sizeBytes, int? width, int? height, bool isSample, int createdBy, String createdByName, bool createdByActive,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt
});




}
/// @nodoc
class _$PhotoCopyWithImpl<$Res>
    implements $PhotoCopyWith<$Res> {
  _$PhotoCopyWithImpl(this._self, this._then);

  final Photo _self;
  final $Res Function(Photo) _then;

/// Create a copy of Photo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? petId = null,Object? petName = freezed,Object? url = null,Object? thumbUrl = freezed,Object? shotDate = null,Object? description = freezed,Object? mimeType = null,Object? sizeBytes = null,Object? width = freezed,Object? height = freezed,Object? isSample = null,Object? createdBy = null,Object? createdByName = null,Object? createdByActive = null,Object? createdAt = null,}) {
  return _then(Photo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as int,petName: freezed == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String?,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,shotDate: null == shotDate ? _self.shotDate : shotDate // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,isSample: null == isSample ? _self.isSample : isSample // ignore: cast_nullable_to_non_nullable
as bool,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdByName: null == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String,createdByActive: null == createdByActive ? _self.createdByActive : createdByActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Photo].
extension PhotoPatterns on Photo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Photo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Photo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Photo value)  $default,){
final _that = this;
switch (_that) {
case _Photo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Photo value)?  $default,){
final _that = this;
switch (_that) {
case _Photo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int petId,  String? petName,  String url,  String? thumbUrl, @JsonKey(fromJson: parseDate, toJson: formatDate)  DateTime shotDate,  String? description,  String mimeType,  int sizeBytes,  int? width,  int? height,  bool isSample,  int createdBy,  String createdByName,  bool createdByActive, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Photo() when $default != null:
return $default(_that.id,_that.petId,_that.petName,_that.url,_that.thumbUrl,_that.shotDate,_that.description,_that.mimeType,_that.sizeBytes,_that.width,_that.height,_that.isSample,_that.createdBy,_that.createdByName,_that.createdByActive,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int petId,  String? petName,  String url,  String? thumbUrl, @JsonKey(fromJson: parseDate, toJson: formatDate)  DateTime shotDate,  String? description,  String mimeType,  int sizeBytes,  int? width,  int? height,  bool isSample,  int createdBy,  String createdByName,  bool createdByActive, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Photo():
return $default(_that.id,_that.petId,_that.petName,_that.url,_that.thumbUrl,_that.shotDate,_that.description,_that.mimeType,_that.sizeBytes,_that.width,_that.height,_that.isSample,_that.createdBy,_that.createdByName,_that.createdByActive,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int petId,  String? petName,  String url,  String? thumbUrl, @JsonKey(fromJson: parseDate, toJson: formatDate)  DateTime shotDate,  String? description,  String mimeType,  int sizeBytes,  int? width,  int? height,  bool isSample,  int createdBy,  String createdByName,  bool createdByActive, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Photo() when $default != null:
return $default(_that.id,_that.petId,_that.petName,_that.url,_that.thumbUrl,_that.shotDate,_that.description,_that.mimeType,_that.sizeBytes,_that.width,_that.height,_that.isSample,_that.createdBy,_that.createdByName,_that.createdByActive,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Photo implements Photo {
  const _Photo({required this.id, required this.petId, this.petName, required this.url, this.thumbUrl, @JsonKey(fromJson: parseDate, toJson: formatDate) required this.shotDate, this.description, required this.mimeType, required this.sizeBytes, this.width, this.height, required this.isSample, required this.createdBy, required this.createdByName, required this.createdByActive, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime) required this.createdAt});
  factory _Photo.fromJson(Map<String, dynamic> json) => _$PhotoFromJson(json);

@override final  int id;
@override final  int petId;
@override final  String? petName;
@override final  String url;
@override final  String? thumbUrl;
@override@JsonKey(fromJson: parseDate, toJson: formatDate) final  DateTime shotDate;
@override final  String? description;
@override final  String mimeType;
@override final  int sizeBytes;
@override final  int? width;
@override final  int? height;
@override final  bool isSample;
@override final  int createdBy;
@override final  String createdByName;
@override final  bool createdByActive;
@override@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) final  DateTime createdAt;

/// Create a copy of Photo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoCopyWith<_Photo> get copyWith => __$PhotoCopyWithImpl<_Photo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhotoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Photo&&(identical(other.id, id) || other.id == id)&&(identical(other.petId, petId) || other.petId == petId)&&(identical(other.petName, petName) || other.petName == petName)&&(identical(other.url, url) || other.url == url)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl)&&(identical(other.shotDate, shotDate) || other.shotDate == shotDate)&&(identical(other.description, description) || other.description == description)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.isSample, isSample) || other.isSample == isSample)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.createdByActive, createdByActive) || other.createdByActive == createdByActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,petId,petName,url,thumbUrl,shotDate,description,mimeType,sizeBytes,width,height,isSample,createdBy,createdByName,createdByActive,createdAt);
}

@override
String toString() {
    return 'Photo(id: $id, petId: $petId, petName: $petName, url: $url, thumbUrl: $thumbUrl, shotDate: $shotDate, description: $description, mimeType: $mimeType, sizeBytes: $sizeBytes, width: $width, height: $height, isSample: $isSample, createdBy: $createdBy, createdByName: $createdByName, createdByActive: $createdByActive, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PhotoCopyWith<$Res> implements $PhotoCopyWith<$Res> {
  factory _$PhotoCopyWith(_Photo value, $Res Function(_Photo) _then) = __$PhotoCopyWithImpl;
@override @useResult
$Res call({
 int id, int petId, String? petName, String url, String? thumbUrl,@JsonKey(fromJson: parseDate, toJson: formatDate) DateTime shotDate, String? description, String mimeType, int sizeBytes, int? width, int? height, bool isSample, int createdBy, String createdByName, bool createdByActive,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt
});




}
/// @nodoc
class __$PhotoCopyWithImpl<$Res>
    implements _$PhotoCopyWith<$Res> {
  __$PhotoCopyWithImpl(this._self, this._then);

  final _Photo _self;
  final $Res Function(_Photo) _then;

/// Create a copy of Photo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? petId = null,Object? petName = freezed,Object? url = null,Object? thumbUrl = freezed,Object? shotDate = null,Object? description = freezed,Object? mimeType = null,Object? sizeBytes = null,Object? width = freezed,Object? height = freezed,Object? isSample = null,Object? createdBy = null,Object? createdByName = null,Object? createdByActive = null,Object? createdAt = null,}) {
  return _then(_Photo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,petId: null == petId ? _self.petId : petId // ignore: cast_nullable_to_non_nullable
as int,petName: freezed == petName ? _self.petName : petName // ignore: cast_nullable_to_non_nullable
as String?,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,shotDate: null == shotDate ? _self.shotDate : shotDate // ignore: cast_nullable_to_non_nullable
as DateTime,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int?,isSample: null == isSample ? _self.isSample : isSample // ignore: cast_nullable_to_non_nullable
as bool,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int,createdByName: null == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String,createdByActive: null == createdByActive ? _self.createdByActive : createdByActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$PhotoPage {

 List<Photo> get list; int get total; int get page; int get size;
/// Create a copy of PhotoPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoPageCopyWith<PhotoPage> get copyWith => _$PhotoPageCopyWithImpl<PhotoPage>(this as PhotoPage, _$identity);

  /// Serializes this PhotoPage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PhotoPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoPage&&const DeepCollectionEquality().equals(other.list, _this.list)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.size, _this.size) || other.size == _this.size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PhotoPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.list),_this.total,_this.page,_this.size);
}

@override
String toString() {
  final _this = this as PhotoPage;
  return 'PhotoPage(list: ${_this.list}, total: ${_this.total}, page: ${_this.page}, size: ${_this.size})';
}


}

/// @nodoc
abstract mixin class $PhotoPageCopyWith<$Res>  {
  factory $PhotoPageCopyWith(PhotoPage value, $Res Function(PhotoPage) _then) = _$PhotoPageCopyWithImpl;
@useResult
$Res call({
 List<Photo> list, int total, int page, int size
});




}
/// @nodoc
class _$PhotoPageCopyWithImpl<$Res>
    implements $PhotoPageCopyWith<$Res> {
  _$PhotoPageCopyWithImpl(this._self, this._then);

  final PhotoPage _self;
  final $Res Function(PhotoPage) _then;

/// Create a copy of PhotoPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? list = null,Object? total = null,Object? page = null,Object? size = null,}) {
  return _then(PhotoPage(
list: null == list ? _self.list : list // ignore: cast_nullable_to_non_nullable
as List<Photo>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoPage].
extension PhotoPagePatterns on PhotoPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoPage value)  $default,){
final _that = this;
switch (_that) {
case _PhotoPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoPage value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Photo> list,  int total,  int page,  int size)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoPage() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Photo> list,  int total,  int page,  int size)  $default,) {final _that = this;
switch (_that) {
case _PhotoPage():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Photo> list,  int total,  int page,  int size)?  $default,) {final _that = this;
switch (_that) {
case _PhotoPage() when $default != null:
return $default(_that.list,_that.total,_that.page,_that.size);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhotoPage implements PhotoPage {
  const _PhotoPage({required  List<Photo> list, required this.total, required this.page, required this.size}): _list = list;
  factory _PhotoPage.fromJson(Map<String, dynamic> json) => _$PhotoPageFromJson(json);

 final  List<Photo> _list;
@override List<Photo> get list {
  if (_list is EqualUnmodifiableListView) return _list;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_list);
}

@override final  int total;
@override final  int page;
@override final  int size;

/// Create a copy of PhotoPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoPageCopyWith<_PhotoPage> get copyWith => __$PhotoPageCopyWithImpl<_PhotoPage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhotoPageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoPage&&const DeepCollectionEquality().equals(other.list, _list)&&(identical(other.total, total) || other.total == total)&&(identical(other.page, page) || other.page == page)&&(identical(other.size, size) || other.size == size));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_list),total,page,size);
}

@override
String toString() {
    return 'PhotoPage(list: $list, total: $total, page: $page, size: $size)';
}


}

/// @nodoc
abstract mixin class _$PhotoPageCopyWith<$Res> implements $PhotoPageCopyWith<$Res> {
  factory _$PhotoPageCopyWith(_PhotoPage value, $Res Function(_PhotoPage) _then) = __$PhotoPageCopyWithImpl;
@override @useResult
$Res call({
 List<Photo> list, int total, int page, int size
});




}
/// @nodoc
class __$PhotoPageCopyWithImpl<$Res>
    implements _$PhotoPageCopyWith<$Res> {
  __$PhotoPageCopyWithImpl(this._self, this._then);

  final _PhotoPage _self;
  final $Res Function(_PhotoPage) _then;

/// Create a copy of PhotoPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? list = null,Object? total = null,Object? page = null,Object? size = null,}) {
  return _then(_PhotoPage(
list: null == list ? _self._list : list // ignore: cast_nullable_to_non_nullable
as List<Photo>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
