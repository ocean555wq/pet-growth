import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_converters.dart';

part 'diary.freezed.dart';
part 'diary.g.dart';

@freezed
abstract class Diary with _$Diary {
  const factory Diary({
    required int id,
    required int petId,
    required String content,
    bool? truncated,
    required int createdBy,
    required String createdByName,
    required bool createdByActive,
    @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)
    required DateTime createdAt,
    @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)
    required DateTime updatedAt,
  }) = _Diary;

  factory Diary.fromJson(Map<String, dynamic> json) => _$DiaryFromJson(json);
}

@freezed
abstract class DiaryPage with _$DiaryPage {
  const factory DiaryPage({
    required List<Diary> list,
    required int total,
    required int page,
    required int size,
  }) = _DiaryPage;

  factory DiaryPage.fromJson(Map<String, dynamic> json) =>
      _$DiaryPageFromJson(json);
}
