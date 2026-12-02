// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Photo _$PhotoFromJson(Map<String, dynamic> json) => _Photo(
  id: (json['id'] as num).toInt(),
  petId: (json['petId'] as num).toInt(),
  petName: json['petName'] as String?,
  url: json['url'] as String,
  thumbUrl: json['thumbUrl'] as String?,
  shotDate: parseDate(json['shotDate']),
  description: json['description'] as String?,
  mimeType: json['mimeType'] as String,
  sizeBytes: (json['sizeBytes'] as num).toInt(),
  width: (json['width'] as num?)?.toInt(),
  height: (json['height'] as num?)?.toInt(),
  isSample: json['isSample'] as bool,
  createdBy: (json['createdBy'] as num).toInt(),
  createdByName: json['createdByName'] as String,
  createdByActive: json['createdByActive'] as bool,
  createdAt: parseDateTime(json['createdAt']),
);

Map<String, dynamic> _$PhotoToJson(_Photo instance) => <String, dynamic>{
  'id': instance.id,
  'petId': instance.petId,
  'petName': ?instance.petName,
  'url': instance.url,
  'thumbUrl': ?instance.thumbUrl,
  'shotDate': formatDate(instance.shotDate),
  'description': ?instance.description,
  'mimeType': instance.mimeType,
  'sizeBytes': instance.sizeBytes,
  'width': ?instance.width,
  'height': ?instance.height,
  'isSample': instance.isSample,
  'createdBy': instance.createdBy,
  'createdByName': instance.createdByName,
  'createdByActive': instance.createdByActive,
  'createdAt': formatDateTime(instance.createdAt),
};

_PhotoPage _$PhotoPageFromJson(Map<String, dynamic> json) => _PhotoPage(
  list: (json['list'] as List<dynamic>)
      .map((e) => Photo.fromJson(e as Map<String, dynamic>))
      .toList(),
  total: (json['total'] as num).toInt(),
  page: (json['page'] as num).toInt(),
  size: (json['size'] as num).toInt(),
);

Map<String, dynamic> _$PhotoPageToJson(_PhotoPage instance) =>
    <String, dynamic>{
      'list': instance.list.map((e) => e.toJson()).toList(),
      'total': instance.total,
      'page': instance.page,
      'size': instance.size,
    };
