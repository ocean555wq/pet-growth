import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_converters.dart';

part 'photo.freezed.dart';
part 'photo.g.dart';

@freezed
abstract class Photo with _$Photo {
  const factory Photo({
    required int id,
    required int petId,
    String? petName,
    required String url,
    String? thumbUrl,
    @JsonKey(fromJson: parseDate, toJson: formatDate)
    required DateTime shotDate,
    String? description,
    required String mimeType,
    required int sizeBytes,
    int? width,
    int? height,
    required bool isSample,
    required int createdBy,
    required String createdByName,
    required bool createdByActive,
    @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)
    required DateTime createdAt,
  }) = _Photo;

  factory Photo.fromJson(Map<String, dynamic> json) => _$PhotoFromJson(json);
}

@freezed
abstract class PhotoPage with _$PhotoPage {
  const factory PhotoPage({
    required List<Photo> list,
    required int total,
    required int page,
    required int size,
  }) = _PhotoPage;

  factory PhotoPage.fromJson(Map<String, dynamic> json) =>
      _$PhotoPageFromJson(json);
}
