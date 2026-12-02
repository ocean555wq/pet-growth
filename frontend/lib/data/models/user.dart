import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_converters.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required int id,
    required String account,
    String? nickname,
    required int status,
    @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)
    required DateTime createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
