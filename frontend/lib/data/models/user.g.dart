// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  id: (json['id'] as num).toInt(),
  account: json['account'] as String,
  nickname: json['nickname'] as String?,
  status: (json['status'] as num).toInt(),
  createdAt: parseDateTime(json['createdAt']),
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'account': instance.account,
  'nickname': ?instance.nickname,
  'status': instance.status,
  'createdAt': formatDateTime(instance.createdAt),
};
