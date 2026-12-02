// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Family _$FamilyFromJson(Map<String, dynamic> json) => _Family(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  status: (json['status'] as num).toInt(),
  myRole: json['myRole'] as String?,
  inviteExpiresAt: parseDateTimeOrNull(json['inviteExpiresAt']),
  inviteRemainingUses: (json['inviteRemainingUses'] as num?)?.toInt(),
  dissolvedAt: parseDateTimeOrNull(json['dissolvedAt']),
  createdAt: parseDateTime(json['createdAt']),
);

Map<String, dynamic> _$FamilyToJson(_Family instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'status': instance.status,
  'myRole': ?instance.myRole,
  'inviteExpiresAt': ?formatDateTimeOrNull(instance.inviteExpiresAt),
  'inviteRemainingUses': ?instance.inviteRemainingUses,
  'dissolvedAt': ?formatDateTimeOrNull(instance.dissolvedAt),
  'createdAt': formatDateTime(instance.createdAt),
};

_FamilyBrief _$FamilyBriefFromJson(Map<String, dynamic> json) => _FamilyBrief(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  myRole: json['myRole'] as String,
);

Map<String, dynamic> _$FamilyBriefToJson(_FamilyBrief instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'myRole': instance.myRole,
    };

_Member _$MemberFromJson(Map<String, dynamic> json) => _Member(
  userId: (json['userId'] as num).toInt(),
  account: json['account'] as String,
  displayName: json['displayName'] as String,
  role: json['role'] as String,
  joinedAt: parseDateTime(json['joinedAt']),
  isMe: json['isMe'] as bool,
);

Map<String, dynamic> _$MemberToJson(_Member instance) => <String, dynamic>{
  'userId': instance.userId,
  'account': instance.account,
  'displayName': instance.displayName,
  'role': instance.role,
  'joinedAt': formatDateTime(instance.joinedAt),
  'isMe': instance.isMe,
};

_FamilyCurrent _$FamilyCurrentFromJson(Map<String, dynamic> json) =>
    _FamilyCurrent(
      family: Family.fromJson(json['family'] as Map<String, dynamic>),
      myRole: json['myRole'] as String,
      myUserId: (json['myUserId'] as num).toInt(),
      members: (json['members'] as List<dynamic>)
          .map((e) => Member.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FamilyCurrentToJson(_FamilyCurrent instance) =>
    <String, dynamic>{
      'family': instance.family.toJson(),
      'myRole': instance.myRole,
      'myUserId': instance.myUserId,
      'members': instance.members.map((e) => e.toJson()).toList(),
    };

_JoinFamilyResult _$JoinFamilyResultFromJson(Map<String, dynamic> json) =>
    _JoinFamilyResult(
      family: Family.fromJson(json['family'] as Map<String, dynamic>),
      myRole: json['myRole'] as String,
      myUserId: (json['myUserId'] as num).toInt(),
    );

Map<String, dynamic> _$JoinFamilyResultToJson(_JoinFamilyResult instance) =>
    <String, dynamic>{
      'family': instance.family.toJson(),
      'myRole': instance.myRole,
      'myUserId': instance.myUserId,
    };

_InviteCode _$InviteCodeFromJson(Map<String, dynamic> json) => _InviteCode(
  inviteCode: json['inviteCode'] as String,
  expiresAt: parseDateTime(json['expiresAt']),
  remainingUses: (json['remainingUses'] as num).toInt(),
);

Map<String, dynamic> _$InviteCodeToJson(_InviteCode instance) =>
    <String, dynamic>{
      'inviteCode': instance.inviteCode,
      'expiresAt': formatDateTime(instance.expiresAt),
      'remainingUses': instance.remainingUses,
    };

_TransferResult _$TransferResultFromJson(Map<String, dynamic> json) =>
    _TransferResult(
      oldRole: json['oldRole'] as String,
      newRole: json['newRole'] as String,
    );

Map<String, dynamic> _$TransferResultToJson(_TransferResult instance) =>
    <String, dynamic>{'oldRole': instance.oldRole, 'newRole': instance.newRole};
