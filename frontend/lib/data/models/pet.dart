import 'package:freezed_annotation/freezed_annotation.dart';

import 'json_converters.dart';

part 'pet.freezed.dart';
part 'pet.g.dart';

@freezed
abstract class Pet with _$Pet {
  const factory Pet({
    required int id,
    required String name,
    required String type,
    String? avatarUrl,
    String? breed,
    @JsonKey(fromJson: parseDateOrNull, toJson: formatDateOrNull)
    DateTime? birthDate,
    String? note,
    required int sampleCount,
    required bool recognizable,
    @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)
    required DateTime createdAt,
    required int createdBy,
    String? createdByName,
  }) = _Pet;

  factory Pet.fromJson(Map<String, dynamic> json) => _$PetFromJson(json);
}

@freezed
abstract class PetSample with _$PetSample {
  const factory PetSample({
    required int id,
    required int petId,
    required int photoId,
    required String url,
    String? thumbUrl,
    @JsonKey(fromJson: parseDateTime, toJson: formatDateTime)
    required DateTime createdAt,
    required int createdBy,
    required String createdByName,
  }) = _PetSample;

  factory PetSample.fromJson(Map<String, dynamic> json) =>
      _$PetSampleFromJson(json);
}

@freezed
abstract class SamplePage with _$SamplePage {
  const factory SamplePage({
    required List<PetSample> list,
    required int total,
    required int page,
    required int size,
    required int sampleMinCount,
    required String modelVersion,
  }) = _SamplePage;

  factory SamplePage.fromJson(Map<String, dynamic> json) =>
      _$SamplePageFromJson(json);
}
