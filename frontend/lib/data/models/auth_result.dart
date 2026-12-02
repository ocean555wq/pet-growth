import 'package:freezed_annotation/freezed_annotation.dart';

import 'family.dart';
import 'user.dart';

part 'auth_result.freezed.dart';
part 'auth_result.g.dart';

@freezed
abstract class LoginResult with _$LoginResult {
  const factory LoginResult({
    required String accessToken,
    required String refreshToken,
    required String tokenType,
    required int expiresIn,
    required User user,
    FamilyBrief? family,
  }) = _LoginResult;

  factory LoginResult.fromJson(Map<String, dynamic> json) =>
      _$LoginResultFromJson(json);
}

@freezed
abstract class RefreshResult with _$RefreshResult {
  const factory RefreshResult({
    required String accessToken,
    required String refreshToken,
    required String tokenType,
    required int expiresIn,
  }) = _RefreshResult;

  factory RefreshResult.fromJson(Map<String, dynamic> json) =>
      _$RefreshResultFromJson(json);
}
