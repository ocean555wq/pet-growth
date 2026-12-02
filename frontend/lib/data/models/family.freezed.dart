// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'family.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Family {

 int get id; String get name; int get status; String? get myRole;@JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) DateTime? get inviteExpiresAt; int? get inviteRemainingUses;@JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) DateTime? get dissolvedAt;@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime get createdAt;
/// Create a copy of Family
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FamilyCopyWith<Family> get copyWith => _$FamilyCopyWithImpl<Family>(this as Family, _$identity);

  /// Serializes this Family to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Family;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Family&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole)&&(identical(other.inviteExpiresAt, _this.inviteExpiresAt) || other.inviteExpiresAt == _this.inviteExpiresAt)&&(identical(other.inviteRemainingUses, _this.inviteRemainingUses) || other.inviteRemainingUses == _this.inviteRemainingUses)&&(identical(other.dissolvedAt, _this.dissolvedAt) || other.dissolvedAt == _this.dissolvedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Family;
  return Object.hash(runtimeType,_this.id,_this.name,_this.status,_this.myRole,_this.inviteExpiresAt,_this.inviteRemainingUses,_this.dissolvedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as Family;
  return 'Family(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, myRole: ${_this.myRole}, inviteExpiresAt: ${_this.inviteExpiresAt}, inviteRemainingUses: ${_this.inviteRemainingUses}, dissolvedAt: ${_this.dissolvedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $FamilyCopyWith<$Res>  {
  factory $FamilyCopyWith(Family value, $Res Function(Family) _then) = _$FamilyCopyWithImpl;
@useResult
$Res call({
 int id, String name, int status, String? myRole,@JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) DateTime? inviteExpiresAt, int? inviteRemainingUses,@JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) DateTime? dissolvedAt,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt
});




}
/// @nodoc
class _$FamilyCopyWithImpl<$Res>
    implements $FamilyCopyWith<$Res> {
  _$FamilyCopyWithImpl(this._self, this._then);

  final Family _self;
  final $Res Function(Family) _then;

/// Create a copy of Family
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? myRole = freezed,Object? inviteExpiresAt = freezed,Object? inviteRemainingUses = freezed,Object? dissolvedAt = freezed,Object? createdAt = null,}) {
  return _then(Family(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,inviteExpiresAt: freezed == inviteExpiresAt ? _self.inviteExpiresAt : inviteExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,inviteRemainingUses: freezed == inviteRemainingUses ? _self.inviteRemainingUses : inviteRemainingUses // ignore: cast_nullable_to_non_nullable
as int?,dissolvedAt: freezed == dissolvedAt ? _self.dissolvedAt : dissolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Family].
extension FamilyPatterns on Family {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Family value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Family() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Family value)  $default,){
final _that = this;
switch (_that) {
case _Family():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Family value)?  $default,){
final _that = this;
switch (_that) {
case _Family() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  int status,  String? myRole, @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull)  DateTime? inviteExpiresAt,  int? inviteRemainingUses, @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull)  DateTime? dissolvedAt, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Family() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.myRole,_that.inviteExpiresAt,_that.inviteRemainingUses,_that.dissolvedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  int status,  String? myRole, @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull)  DateTime? inviteExpiresAt,  int? inviteRemainingUses, @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull)  DateTime? dissolvedAt, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Family():
return $default(_that.id,_that.name,_that.status,_that.myRole,_that.inviteExpiresAt,_that.inviteRemainingUses,_that.dissolvedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  int status,  String? myRole, @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull)  DateTime? inviteExpiresAt,  int? inviteRemainingUses, @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull)  DateTime? dissolvedAt, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Family() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.myRole,_that.inviteExpiresAt,_that.inviteRemainingUses,_that.dissolvedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Family implements Family {
  const _Family({required this.id, required this.name, required this.status, this.myRole, @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) this.inviteExpiresAt, this.inviteRemainingUses, @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) this.dissolvedAt, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime) required this.createdAt});
  factory _Family.fromJson(Map<String, dynamic> json) => _$FamilyFromJson(json);

@override final  int id;
@override final  String name;
@override final  int status;
@override final  String? myRole;
@override@JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) final  DateTime? inviteExpiresAt;
@override final  int? inviteRemainingUses;
@override@JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) final  DateTime? dissolvedAt;
@override@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) final  DateTime createdAt;

/// Create a copy of Family
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FamilyCopyWith<_Family> get copyWith => __$FamilyCopyWithImpl<_Family>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FamilyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Family&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.inviteExpiresAt, inviteExpiresAt) || other.inviteExpiresAt == inviteExpiresAt)&&(identical(other.inviteRemainingUses, inviteRemainingUses) || other.inviteRemainingUses == inviteRemainingUses)&&(identical(other.dissolvedAt, dissolvedAt) || other.dissolvedAt == dissolvedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,status,myRole,inviteExpiresAt,inviteRemainingUses,dissolvedAt,createdAt);
}

@override
String toString() {
    return 'Family(id: $id, name: $name, status: $status, myRole: $myRole, inviteExpiresAt: $inviteExpiresAt, inviteRemainingUses: $inviteRemainingUses, dissolvedAt: $dissolvedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$FamilyCopyWith<$Res> implements $FamilyCopyWith<$Res> {
  factory _$FamilyCopyWith(_Family value, $Res Function(_Family) _then) = __$FamilyCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, int status, String? myRole,@JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) DateTime? inviteExpiresAt, int? inviteRemainingUses,@JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull) DateTime? dissolvedAt,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime createdAt
});




}
/// @nodoc
class __$FamilyCopyWithImpl<$Res>
    implements _$FamilyCopyWith<$Res> {
  __$FamilyCopyWithImpl(this._self, this._then);

  final _Family _self;
  final $Res Function(_Family) _then;

/// Create a copy of Family
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? myRole = freezed,Object? inviteExpiresAt = freezed,Object? inviteRemainingUses = freezed,Object? dissolvedAt = freezed,Object? createdAt = null,}) {
  return _then(_Family(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as int,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,inviteExpiresAt: freezed == inviteExpiresAt ? _self.inviteExpiresAt : inviteExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,inviteRemainingUses: freezed == inviteRemainingUses ? _self.inviteRemainingUses : inviteRemainingUses // ignore: cast_nullable_to_non_nullable
as int?,dissolvedAt: freezed == dissolvedAt ? _self.dissolvedAt : dissolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$FamilyBrief {

 int get id; String get name; String get myRole;
/// Create a copy of FamilyBrief
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FamilyBriefCopyWith<FamilyBrief> get copyWith => _$FamilyBriefCopyWithImpl<FamilyBrief>(this as FamilyBrief, _$identity);

  /// Serializes this FamilyBrief to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FamilyBrief;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FamilyBrief&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FamilyBrief;
  return Object.hash(runtimeType,_this.id,_this.name,_this.myRole);
}

@override
String toString() {
  final _this = this as FamilyBrief;
  return 'FamilyBrief(id: ${_this.id}, name: ${_this.name}, myRole: ${_this.myRole})';
}


}

/// @nodoc
abstract mixin class $FamilyBriefCopyWith<$Res>  {
  factory $FamilyBriefCopyWith(FamilyBrief value, $Res Function(FamilyBrief) _then) = _$FamilyBriefCopyWithImpl;
@useResult
$Res call({
 int id, String name, String myRole
});




}
/// @nodoc
class _$FamilyBriefCopyWithImpl<$Res>
    implements $FamilyBriefCopyWith<$Res> {
  _$FamilyBriefCopyWithImpl(this._self, this._then);

  final FamilyBrief _self;
  final $Res Function(FamilyBrief) _then;

/// Create a copy of FamilyBrief
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? myRole = null,}) {
  return _then(FamilyBrief(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,myRole: null == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FamilyBrief].
extension FamilyBriefPatterns on FamilyBrief {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FamilyBrief value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FamilyBrief() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FamilyBrief value)  $default,){
final _that = this;
switch (_that) {
case _FamilyBrief():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FamilyBrief value)?  $default,){
final _that = this;
switch (_that) {
case _FamilyBrief() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String myRole)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FamilyBrief() when $default != null:
return $default(_that.id,_that.name,_that.myRole);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String myRole)  $default,) {final _that = this;
switch (_that) {
case _FamilyBrief():
return $default(_that.id,_that.name,_that.myRole);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String myRole)?  $default,) {final _that = this;
switch (_that) {
case _FamilyBrief() when $default != null:
return $default(_that.id,_that.name,_that.myRole);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FamilyBrief implements FamilyBrief {
  const _FamilyBrief({required this.id, required this.name, required this.myRole});
  factory _FamilyBrief.fromJson(Map<String, dynamic> json) => _$FamilyBriefFromJson(json);

@override final  int id;
@override final  String name;
@override final  String myRole;

/// Create a copy of FamilyBrief
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FamilyBriefCopyWith<_FamilyBrief> get copyWith => __$FamilyBriefCopyWithImpl<_FamilyBrief>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FamilyBriefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FamilyBrief&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.myRole, myRole) || other.myRole == myRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,myRole);
}

@override
String toString() {
    return 'FamilyBrief(id: $id, name: $name, myRole: $myRole)';
}


}

/// @nodoc
abstract mixin class _$FamilyBriefCopyWith<$Res> implements $FamilyBriefCopyWith<$Res> {
  factory _$FamilyBriefCopyWith(_FamilyBrief value, $Res Function(_FamilyBrief) _then) = __$FamilyBriefCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String myRole
});




}
/// @nodoc
class __$FamilyBriefCopyWithImpl<$Res>
    implements _$FamilyBriefCopyWith<$Res> {
  __$FamilyBriefCopyWithImpl(this._self, this._then);

  final _FamilyBrief _self;
  final $Res Function(_FamilyBrief) _then;

/// Create a copy of FamilyBrief
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? myRole = null,}) {
  return _then(_FamilyBrief(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,myRole: null == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Member {

 int get userId; String get account; String get displayName; String get role;@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime get joinedAt; bool get isMe;
/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberCopyWith<Member> get copyWith => _$MemberCopyWithImpl<Member>(this as Member, _$identity);

  /// Serializes this Member to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Member;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Member&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.isMe, _this.isMe) || other.isMe == _this.isMe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Member;
  return Object.hash(runtimeType,_this.userId,_this.account,_this.displayName,_this.role,_this.joinedAt,_this.isMe);
}

@override
String toString() {
  final _this = this as Member;
  return 'Member(userId: ${_this.userId}, account: ${_this.account}, displayName: ${_this.displayName}, role: ${_this.role}, joinedAt: ${_this.joinedAt}, isMe: ${_this.isMe})';
}


}

/// @nodoc
abstract mixin class $MemberCopyWith<$Res>  {
  factory $MemberCopyWith(Member value, $Res Function(Member) _then) = _$MemberCopyWithImpl;
@useResult
$Res call({
 int userId, String account, String displayName, String role,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime joinedAt, bool isMe
});




}
/// @nodoc
class _$MemberCopyWithImpl<$Res>
    implements $MemberCopyWith<$Res> {
  _$MemberCopyWithImpl(this._self, this._then);

  final Member _self;
  final $Res Function(Member) _then;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? account = null,Object? displayName = null,Object? role = null,Object? joinedAt = null,Object? isMe = null,}) {
  return _then(Member(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Member].
extension MemberPatterns on Member {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Member value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Member() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Member value)  $default,){
final _that = this;
switch (_that) {
case _Member():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Member value)?  $default,){
final _that = this;
switch (_that) {
case _Member() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int userId,  String account,  String displayName,  String role, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime joinedAt,  bool isMe)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Member() when $default != null:
return $default(_that.userId,_that.account,_that.displayName,_that.role,_that.joinedAt,_that.isMe);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int userId,  String account,  String displayName,  String role, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime joinedAt,  bool isMe)  $default,) {final _that = this;
switch (_that) {
case _Member():
return $default(_that.userId,_that.account,_that.displayName,_that.role,_that.joinedAt,_that.isMe);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int userId,  String account,  String displayName,  String role, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime joinedAt,  bool isMe)?  $default,) {final _that = this;
switch (_that) {
case _Member() when $default != null:
return $default(_that.userId,_that.account,_that.displayName,_that.role,_that.joinedAt,_that.isMe);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Member implements Member {
  const _Member({required this.userId, required this.account, required this.displayName, required this.role, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime) required this.joinedAt, required this.isMe});
  factory _Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);

@override final  int userId;
@override final  String account;
@override final  String displayName;
@override final  String role;
@override@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) final  DateTime joinedAt;
@override final  bool isMe;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberCopyWith<_Member> get copyWith => __$MemberCopyWithImpl<_Member>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Member&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.account, account) || other.account == account)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.role, role) || other.role == role)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.isMe, isMe) || other.isMe == isMe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,account,displayName,role,joinedAt,isMe);
}

@override
String toString() {
    return 'Member(userId: $userId, account: $account, displayName: $displayName, role: $role, joinedAt: $joinedAt, isMe: $isMe)';
}


}

/// @nodoc
abstract mixin class _$MemberCopyWith<$Res> implements $MemberCopyWith<$Res> {
  factory _$MemberCopyWith(_Member value, $Res Function(_Member) _then) = __$MemberCopyWithImpl;
@override @useResult
$Res call({
 int userId, String account, String displayName, String role,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime joinedAt, bool isMe
});




}
/// @nodoc
class __$MemberCopyWithImpl<$Res>
    implements _$MemberCopyWith<$Res> {
  __$MemberCopyWithImpl(this._self, this._then);

  final _Member _self;
  final $Res Function(_Member) _then;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? account = null,Object? displayName = null,Object? role = null,Object? joinedAt = null,Object? isMe = null,}) {
  return _then(_Member(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isMe: null == isMe ? _self.isMe : isMe // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$FamilyCurrent {

 Family get family; String get myRole; int get myUserId; List<Member> get members;
/// Create a copy of FamilyCurrent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FamilyCurrentCopyWith<FamilyCurrent> get copyWith => _$FamilyCurrentCopyWithImpl<FamilyCurrent>(this as FamilyCurrent, _$identity);

  /// Serializes this FamilyCurrent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FamilyCurrent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FamilyCurrent&&(identical(other.family, _this.family) || other.family == _this.family)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole)&&(identical(other.myUserId, _this.myUserId) || other.myUserId == _this.myUserId)&&const DeepCollectionEquality().equals(other.members, _this.members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FamilyCurrent;
  return Object.hash(runtimeType,_this.family,_this.myRole,_this.myUserId,const DeepCollectionEquality().hash(_this.members));
}

@override
String toString() {
  final _this = this as FamilyCurrent;
  return 'FamilyCurrent(family: ${_this.family}, myRole: ${_this.myRole}, myUserId: ${_this.myUserId}, members: ${_this.members})';
}


}

/// @nodoc
abstract mixin class $FamilyCurrentCopyWith<$Res>  {
  factory $FamilyCurrentCopyWith(FamilyCurrent value, $Res Function(FamilyCurrent) _then) = _$FamilyCurrentCopyWithImpl;
@useResult
$Res call({
 Family family, String myRole, int myUserId, List<Member> members
});


$FamilyCopyWith<$Res> get family;

}
/// @nodoc
class _$FamilyCurrentCopyWithImpl<$Res>
    implements $FamilyCurrentCopyWith<$Res> {
  _$FamilyCurrentCopyWithImpl(this._self, this._then);

  final FamilyCurrent _self;
  final $Res Function(FamilyCurrent) _then;

/// Create a copy of FamilyCurrent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? family = null,Object? myRole = null,Object? myUserId = null,Object? members = null,}) {
  return _then(FamilyCurrent(
family: null == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family,myRole: null == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String,myUserId: null == myUserId ? _self.myUserId : myUserId // ignore: cast_nullable_to_non_nullable
as int,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<Member>,
  ));
}
/// Create a copy of FamilyCurrent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FamilyCopyWith<$Res> get family {
  
  return $FamilyCopyWith<$Res>(_self.family, (value) {
    return _then(_self.copyWith(family: value));
  });
}
}


/// Adds pattern-matching-related methods to [FamilyCurrent].
extension FamilyCurrentPatterns on FamilyCurrent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FamilyCurrent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FamilyCurrent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FamilyCurrent value)  $default,){
final _that = this;
switch (_that) {
case _FamilyCurrent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FamilyCurrent value)?  $default,){
final _that = this;
switch (_that) {
case _FamilyCurrent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Family family,  String myRole,  int myUserId,  List<Member> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FamilyCurrent() when $default != null:
return $default(_that.family,_that.myRole,_that.myUserId,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Family family,  String myRole,  int myUserId,  List<Member> members)  $default,) {final _that = this;
switch (_that) {
case _FamilyCurrent():
return $default(_that.family,_that.myRole,_that.myUserId,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Family family,  String myRole,  int myUserId,  List<Member> members)?  $default,) {final _that = this;
switch (_that) {
case _FamilyCurrent() when $default != null:
return $default(_that.family,_that.myRole,_that.myUserId,_that.members);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FamilyCurrent implements FamilyCurrent {
  const _FamilyCurrent({required this.family, required this.myRole, required this.myUserId, required  List<Member> members}): _members = members;
  factory _FamilyCurrent.fromJson(Map<String, dynamic> json) => _$FamilyCurrentFromJson(json);

@override final  Family family;
@override final  String myRole;
@override final  int myUserId;
 final  List<Member> _members;
@override List<Member> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of FamilyCurrent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FamilyCurrentCopyWith<_FamilyCurrent> get copyWith => __$FamilyCurrentCopyWithImpl<_FamilyCurrent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FamilyCurrentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FamilyCurrent&&(identical(other.family, family) || other.family == family)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.myUserId, myUserId) || other.myUserId == myUserId)&&const DeepCollectionEquality().equals(other.members, _members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,family,myRole,myUserId,const DeepCollectionEquality().hash(_members));
}

@override
String toString() {
    return 'FamilyCurrent(family: $family, myRole: $myRole, myUserId: $myUserId, members: $members)';
}


}

/// @nodoc
abstract mixin class _$FamilyCurrentCopyWith<$Res> implements $FamilyCurrentCopyWith<$Res> {
  factory _$FamilyCurrentCopyWith(_FamilyCurrent value, $Res Function(_FamilyCurrent) _then) = __$FamilyCurrentCopyWithImpl;
@override @useResult
$Res call({
 Family family, String myRole, int myUserId, List<Member> members
});


@override $FamilyCopyWith<$Res> get family;

}
/// @nodoc
class __$FamilyCurrentCopyWithImpl<$Res>
    implements _$FamilyCurrentCopyWith<$Res> {
  __$FamilyCurrentCopyWithImpl(this._self, this._then);

  final _FamilyCurrent _self;
  final $Res Function(_FamilyCurrent) _then;

/// Create a copy of FamilyCurrent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? family = null,Object? myRole = null,Object? myUserId = null,Object? members = null,}) {
  return _then(_FamilyCurrent(
family: null == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family,myRole: null == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String,myUserId: null == myUserId ? _self.myUserId : myUserId // ignore: cast_nullable_to_non_nullable
as int,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<Member>,
  ));
}

/// Create a copy of FamilyCurrent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FamilyCopyWith<$Res> get family {
  
  return $FamilyCopyWith<$Res>(_self.family, (value) {
    return _then(_self.copyWith(family: value));
  });
}
}


/// @nodoc
mixin _$JoinFamilyResult {

 Family get family; String get myRole; int get myUserId;
/// Create a copy of JoinFamilyResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinFamilyResultCopyWith<JoinFamilyResult> get copyWith => _$JoinFamilyResultCopyWithImpl<JoinFamilyResult>(this as JoinFamilyResult, _$identity);

  /// Serializes this JoinFamilyResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JoinFamilyResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinFamilyResult&&(identical(other.family, _this.family) || other.family == _this.family)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole)&&(identical(other.myUserId, _this.myUserId) || other.myUserId == _this.myUserId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JoinFamilyResult;
  return Object.hash(runtimeType,_this.family,_this.myRole,_this.myUserId);
}

@override
String toString() {
  final _this = this as JoinFamilyResult;
  return 'JoinFamilyResult(family: ${_this.family}, myRole: ${_this.myRole}, myUserId: ${_this.myUserId})';
}


}

/// @nodoc
abstract mixin class $JoinFamilyResultCopyWith<$Res>  {
  factory $JoinFamilyResultCopyWith(JoinFamilyResult value, $Res Function(JoinFamilyResult) _then) = _$JoinFamilyResultCopyWithImpl;
@useResult
$Res call({
 Family family, String myRole, int myUserId
});


$FamilyCopyWith<$Res> get family;

}
/// @nodoc
class _$JoinFamilyResultCopyWithImpl<$Res>
    implements $JoinFamilyResultCopyWith<$Res> {
  _$JoinFamilyResultCopyWithImpl(this._self, this._then);

  final JoinFamilyResult _self;
  final $Res Function(JoinFamilyResult) _then;

/// Create a copy of JoinFamilyResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? family = null,Object? myRole = null,Object? myUserId = null,}) {
  return _then(JoinFamilyResult(
family: null == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family,myRole: null == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String,myUserId: null == myUserId ? _self.myUserId : myUserId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of JoinFamilyResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FamilyCopyWith<$Res> get family {
  
  return $FamilyCopyWith<$Res>(_self.family, (value) {
    return _then(_self.copyWith(family: value));
  });
}
}


/// Adds pattern-matching-related methods to [JoinFamilyResult].
extension JoinFamilyResultPatterns on JoinFamilyResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinFamilyResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinFamilyResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinFamilyResult value)  $default,){
final _that = this;
switch (_that) {
case _JoinFamilyResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinFamilyResult value)?  $default,){
final _that = this;
switch (_that) {
case _JoinFamilyResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Family family,  String myRole,  int myUserId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinFamilyResult() when $default != null:
return $default(_that.family,_that.myRole,_that.myUserId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Family family,  String myRole,  int myUserId)  $default,) {final _that = this;
switch (_that) {
case _JoinFamilyResult():
return $default(_that.family,_that.myRole,_that.myUserId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Family family,  String myRole,  int myUserId)?  $default,) {final _that = this;
switch (_that) {
case _JoinFamilyResult() when $default != null:
return $default(_that.family,_that.myRole,_that.myUserId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JoinFamilyResult implements JoinFamilyResult {
  const _JoinFamilyResult({required this.family, required this.myRole, required this.myUserId});
  factory _JoinFamilyResult.fromJson(Map<String, dynamic> json) => _$JoinFamilyResultFromJson(json);

@override final  Family family;
@override final  String myRole;
@override final  int myUserId;

/// Create a copy of JoinFamilyResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinFamilyResultCopyWith<_JoinFamilyResult> get copyWith => __$JoinFamilyResultCopyWithImpl<_JoinFamilyResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JoinFamilyResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinFamilyResult&&(identical(other.family, family) || other.family == family)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&(identical(other.myUserId, myUserId) || other.myUserId == myUserId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,family,myRole,myUserId);
}

@override
String toString() {
    return 'JoinFamilyResult(family: $family, myRole: $myRole, myUserId: $myUserId)';
}


}

/// @nodoc
abstract mixin class _$JoinFamilyResultCopyWith<$Res> implements $JoinFamilyResultCopyWith<$Res> {
  factory _$JoinFamilyResultCopyWith(_JoinFamilyResult value, $Res Function(_JoinFamilyResult) _then) = __$JoinFamilyResultCopyWithImpl;
@override @useResult
$Res call({
 Family family, String myRole, int myUserId
});


@override $FamilyCopyWith<$Res> get family;

}
/// @nodoc
class __$JoinFamilyResultCopyWithImpl<$Res>
    implements _$JoinFamilyResultCopyWith<$Res> {
  __$JoinFamilyResultCopyWithImpl(this._self, this._then);

  final _JoinFamilyResult _self;
  final $Res Function(_JoinFamilyResult) _then;

/// Create a copy of JoinFamilyResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? family = null,Object? myRole = null,Object? myUserId = null,}) {
  return _then(_JoinFamilyResult(
family: null == family ? _self.family : family // ignore: cast_nullable_to_non_nullable
as Family,myRole: null == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String,myUserId: null == myUserId ? _self.myUserId : myUserId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of JoinFamilyResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FamilyCopyWith<$Res> get family {
  
  return $FamilyCopyWith<$Res>(_self.family, (value) {
    return _then(_self.copyWith(family: value));
  });
}
}


/// @nodoc
mixin _$InviteCode {

 String get inviteCode;@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime get expiresAt; int get remainingUses;
/// Create a copy of InviteCode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteCodeCopyWith<InviteCode> get copyWith => _$InviteCodeCopyWithImpl<InviteCode>(this as InviteCode, _$identity);

  /// Serializes this InviteCode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InviteCode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteCode&&(identical(other.inviteCode, _this.inviteCode) || other.inviteCode == _this.inviteCode)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.remainingUses, _this.remainingUses) || other.remainingUses == _this.remainingUses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InviteCode;
  return Object.hash(runtimeType,_this.inviteCode,_this.expiresAt,_this.remainingUses);
}

@override
String toString() {
  final _this = this as InviteCode;
  return 'InviteCode(inviteCode: ${_this.inviteCode}, expiresAt: ${_this.expiresAt}, remainingUses: ${_this.remainingUses})';
}


}

/// @nodoc
abstract mixin class $InviteCodeCopyWith<$Res>  {
  factory $InviteCodeCopyWith(InviteCode value, $Res Function(InviteCode) _then) = _$InviteCodeCopyWithImpl;
@useResult
$Res call({
 String inviteCode,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime expiresAt, int remainingUses
});




}
/// @nodoc
class _$InviteCodeCopyWithImpl<$Res>
    implements $InviteCodeCopyWith<$Res> {
  _$InviteCodeCopyWithImpl(this._self, this._then);

  final InviteCode _self;
  final $Res Function(InviteCode) _then;

/// Create a copy of InviteCode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inviteCode = null,Object? expiresAt = null,Object? remainingUses = null,}) {
  return _then(InviteCode(
inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,remainingUses: null == remainingUses ? _self.remainingUses : remainingUses // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [InviteCode].
extension InviteCodePatterns on InviteCode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InviteCode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InviteCode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InviteCode value)  $default,){
final _that = this;
switch (_that) {
case _InviteCode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InviteCode value)?  $default,){
final _that = this;
switch (_that) {
case _InviteCode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String inviteCode, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime expiresAt,  int remainingUses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InviteCode() when $default != null:
return $default(_that.inviteCode,_that.expiresAt,_that.remainingUses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String inviteCode, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime expiresAt,  int remainingUses)  $default,) {final _that = this;
switch (_that) {
case _InviteCode():
return $default(_that.inviteCode,_that.expiresAt,_that.remainingUses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String inviteCode, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)  DateTime expiresAt,  int remainingUses)?  $default,) {final _that = this;
switch (_that) {
case _InviteCode() when $default != null:
return $default(_that.inviteCode,_that.expiresAt,_that.remainingUses);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InviteCode implements InviteCode {
  const _InviteCode({required this.inviteCode, @JsonKey(fromJson: parseDateTime, toJson: formatDateTime) required this.expiresAt, required this.remainingUses});
  factory _InviteCode.fromJson(Map<String, dynamic> json) => _$InviteCodeFromJson(json);

@override final  String inviteCode;
@override@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) final  DateTime expiresAt;
@override final  int remainingUses;

/// Create a copy of InviteCode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InviteCodeCopyWith<_InviteCode> get copyWith => __$InviteCodeCopyWithImpl<_InviteCode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InviteCodeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InviteCode&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.remainingUses, remainingUses) || other.remainingUses == remainingUses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,inviteCode,expiresAt,remainingUses);
}

@override
String toString() {
    return 'InviteCode(inviteCode: $inviteCode, expiresAt: $expiresAt, remainingUses: $remainingUses)';
}


}

/// @nodoc
abstract mixin class _$InviteCodeCopyWith<$Res> implements $InviteCodeCopyWith<$Res> {
  factory _$InviteCodeCopyWith(_InviteCode value, $Res Function(_InviteCode) _then) = __$InviteCodeCopyWithImpl;
@override @useResult
$Res call({
 String inviteCode,@JsonKey(fromJson: parseDateTime, toJson: formatDateTime) DateTime expiresAt, int remainingUses
});




}
/// @nodoc
class __$InviteCodeCopyWithImpl<$Res>
    implements _$InviteCodeCopyWith<$Res> {
  __$InviteCodeCopyWithImpl(this._self, this._then);

  final _InviteCode _self;
  final $Res Function(_InviteCode) _then;

/// Create a copy of InviteCode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inviteCode = null,Object? expiresAt = null,Object? remainingUses = null,}) {
  return _then(_InviteCode(
inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,remainingUses: null == remainingUses ? _self.remainingUses : remainingUses // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TransferResult {

 String get oldRole; String get newRole;
/// Create a copy of TransferResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferResultCopyWith<TransferResult> get copyWith => _$TransferResultCopyWithImpl<TransferResult>(this as TransferResult, _$identity);

  /// Serializes this TransferResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransferResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResult&&(identical(other.oldRole, _this.oldRole) || other.oldRole == _this.oldRole)&&(identical(other.newRole, _this.newRole) || other.newRole == _this.newRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransferResult;
  return Object.hash(runtimeType,_this.oldRole,_this.newRole);
}

@override
String toString() {
  final _this = this as TransferResult;
  return 'TransferResult(oldRole: ${_this.oldRole}, newRole: ${_this.newRole})';
}


}

/// @nodoc
abstract mixin class $TransferResultCopyWith<$Res>  {
  factory $TransferResultCopyWith(TransferResult value, $Res Function(TransferResult) _then) = _$TransferResultCopyWithImpl;
@useResult
$Res call({
 String oldRole, String newRole
});




}
/// @nodoc
class _$TransferResultCopyWithImpl<$Res>
    implements $TransferResultCopyWith<$Res> {
  _$TransferResultCopyWithImpl(this._self, this._then);

  final TransferResult _self;
  final $Res Function(TransferResult) _then;

/// Create a copy of TransferResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? oldRole = null,Object? newRole = null,}) {
  return _then(TransferResult(
oldRole: null == oldRole ? _self.oldRole : oldRole // ignore: cast_nullable_to_non_nullable
as String,newRole: null == newRole ? _self.newRole : newRole // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferResult].
extension TransferResultPatterns on TransferResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferResult value)  $default,){
final _that = this;
switch (_that) {
case _TransferResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferResult value)?  $default,){
final _that = this;
switch (_that) {
case _TransferResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String oldRole,  String newRole)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferResult() when $default != null:
return $default(_that.oldRole,_that.newRole);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String oldRole,  String newRole)  $default,) {final _that = this;
switch (_that) {
case _TransferResult():
return $default(_that.oldRole,_that.newRole);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String oldRole,  String newRole)?  $default,) {final _that = this;
switch (_that) {
case _TransferResult() when $default != null:
return $default(_that.oldRole,_that.newRole);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransferResult implements TransferResult {
  const _TransferResult({required this.oldRole, required this.newRole});
  factory _TransferResult.fromJson(Map<String, dynamic> json) => _$TransferResultFromJson(json);

@override final  String oldRole;
@override final  String newRole;

/// Create a copy of TransferResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferResultCopyWith<_TransferResult> get copyWith => __$TransferResultCopyWithImpl<_TransferResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransferResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferResult&&(identical(other.oldRole, oldRole) || other.oldRole == oldRole)&&(identical(other.newRole, newRole) || other.newRole == newRole));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,oldRole,newRole);
}

@override
String toString() {
    return 'TransferResult(oldRole: $oldRole, newRole: $newRole)';
}


}

/// @nodoc
abstract mixin class _$TransferResultCopyWith<$Res> implements $TransferResultCopyWith<$Res> {
  factory _$TransferResultCopyWith(_TransferResult value, $Res Function(_TransferResult) _then) = __$TransferResultCopyWithImpl;
@override @useResult
$Res call({
 String oldRole, String newRole
});




}
/// @nodoc
class __$TransferResultCopyWithImpl<$Res>
    implements _$TransferResultCopyWith<$Res> {
  __$TransferResultCopyWithImpl(this._self, this._then);

  final _TransferResult _self;
  final $Res Function(_TransferResult) _then;

/// Create a copy of TransferResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? oldRole = null,Object? newRole = null,}) {
  return _then(_TransferResult(
oldRole: null == oldRole ? _self.oldRole : oldRole // ignore: cast_nullable_to_non_nullable
as String,newRole: null == newRole ? _self.newRole : newRole // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
