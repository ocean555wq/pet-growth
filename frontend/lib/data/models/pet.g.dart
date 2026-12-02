// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pet.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Pet _$PetFromJson(Map<String, dynamic> json) => _Pet(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  type: json['type'] as String,
  avatarUrl: json['avatarUrl'] as String?,
  breed: json['breed'] as String?,
  birthDate: parseDateOrNull(json['birthDate']),
  note: json['note'] as String?,
  sampleCount: (json['sampleCount'] as num).toInt(),
  recognizable: json['recognizable'] as bool,
  createdAt: parseDateTime(json['createdAt']),
  createdBy: (json['createdBy'] as num).toInt(),
  createdByName: json['createdByName'] as String?,
);

Map<String, dynamic> _$PetToJson(_Pet instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': instance.type,
  'avatarUrl': ?instance.avatarUrl,
  'breed': ?instance.breed,
  'birthDate': ?formatDateOrNull(instance.birthDate),
  'note': ?instance.note,
  'sampleCount': instance.sampleCount,
  'recognizable': instance.recognizable,
  'createdAt': formatDateTime(instance.createdAt),
  'createdBy': instance.createdBy,
  'createdByName': ?instance.createdByName,
};

_PetSample _$PetSampleFromJson(Map<String, dynamic> json) => _PetSample(
  id: (json['id'] as num).toInt(),
  petId: (json['petId'] as num).toInt(),
  photoId: (json['photoId'] as num).toInt(),
  url: json['url'] as String,
  thumbUrl: json['thumbUrl'] as String?,
  createdAt: parseDateTime(json['createdAt']),
  createdBy: (json['createdBy'] as num).toInt(),
  createdByName: json['createdByName'] as String,
);

Map<String, dynamic> _$PetSampleToJson(_PetSample instance) =>
    <String, dynamic>{
      'id': instance.id,
      'petId': instance.petId,
      'photoId': instance.photoId,
      'url': instance.url,
      'thumbUrl': ?instance.thumbUrl,
      'createdAt': formatDateTime(instance.createdAt),
      'createdBy': instance.createdBy,
      'createdByName': instance.createdByName,
    };

_SamplePage _$SamplePageFromJson(Map<String, dynamic> json) => _SamplePage(
  list: (json['list'] as List<dynamic>)
      .map((e) => PetSample.fromJson(e as Map<String, dynamic>))
      .toList(),
  total: (json['total'] as num).toInt(),
  page: (json['page'] as num).toInt(),
  size: (json['size'] as num).toInt(),
  sampleMinCount: (json['sampleMinCount'] as num).toInt(),
  modelVersion: json['modelVersion'] as String,
);

Map<String, dynamic> _$SamplePageToJson(_SamplePage instance) =>
    <String, dynamic>{
      'list': instance.list.map((e) => e.toJson()).toList(),
      'total': instance.total,
      'page': instance.page,
      'size': instance.size,
      'sampleMinCount': instance.sampleMinCount,
      'modelVersion': instance.modelVersion,
    };
