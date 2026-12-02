import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_converters.dart';

part 'family.freezed.dart';
part 'family.g.dart';

@freezed
abstract class Family with _$Family {
  const factory Family({
    required int id,
    required String name,
    required int status,
    String? myRole,
    @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull)
    DateTime? inviteExpiresAt,
    int? inviteRemainingUses,
    @JsonKey(fromJson: parseDateTimeOrNull, toJson: formatDateTimeOrNull)
    DateTime? dissolvedAt,
    @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)
    required DateTime createdAt,
  }) = _Family;

  factory Family.fromJson(Map<String, dynamic> json) => _$FamilyFromJson(json);
}

@freezed
abstract class FamilyBrief with _$FamilyBrief {
  const factory FamilyBrief({
    required int id,
    required String name,
    required String myRole,
  }) = _FamilyBrief;

  factory FamilyBrief.fromJson(Map<String, dynamic> json) =>
      _$FamilyBriefFromJson(json);
}

@freezed
abstract class Member with _$Member {
  const factory Member({
    required int userId,
    required String account,
    required String displayName,
    required String role,
    @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)
    required DateTime joinedAt,
    required bool isMe,
  }) = _Member;

  factory Member.fromJson(Map<String, dynamic> json) =>
      _$MemberFromJson(json);
}

@freezed
abstract class FamilyCurrent with _$FamilyCurrent {
  const factory FamilyCurrent({
    required Family family,
    required String myRole,
    required int myUserId,
    required List<Member> members,
  }) = _FamilyCurrent;

  factory FamilyCurrent.fromJson(Map<String, dynamic> json) =>
      _$FamilyCurrentFromJson(json);
}

@freezed
abstract class JoinFamilyResult with _$JoinFamilyResult {
  const factory JoinFamilyResult({
    required Family family,
    required String myRole,
    required int myUserId,
  }) = _JoinFamilyResult;

  factory JoinFamilyResult.fromJson(Map<String, dynamic> json) =>
      _$JoinFamilyResultFromJson(json);
}

@freezed
abstract class InviteCode with _$InviteCode {
  const factory InviteCode({
    required String inviteCode,
    @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)
    required DateTime expiresAt,
    required int remainingUses,
  }) = _InviteCode;

  factory InviteCode.fromJson(Map<String, dynamic> json) =>
      _$InviteCodeFromJson(json);
}

@freezed
abstract class TransferResult with _$TransferResult {
  const factory TransferResult({
    required String oldRole,
    required String newRole,
  }) = _TransferResult;

  factory TransferResult.fromJson(Map<String, dynamic> json) =>
      _$TransferResultFromJson(json);
}
