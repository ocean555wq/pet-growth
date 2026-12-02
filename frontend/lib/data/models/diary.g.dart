// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Diary _$DiaryFromJson(Map<String, dynamic> json) => _Diary(
  id: (json['id'] as num).toInt(),
  petId: (json['petId'] as num).toInt(),
  content: json['content'] as String,
  truncated: json['truncated'] as bool?,
  createdBy: (json['createdBy'] as num).toInt(),
  createdByName: json['createdByName'] as String,
  createdByActive: json['createdByActive'] as bool,
  createdAt: parseDateTime(json['createdAt']),
  updatedAt: parseDateTime(json['updatedAt']),
);

Map<String, dynamic> _$DiaryToJson(_Diary instance) => <String, dynamic>{
  'id': instance.id,
  'petId': instance.petId,
  'content': instance.content,
  'truncated': ?instance.truncated,
  'createdBy': instance.createdBy,
  'createdByName': instance.createdByName,
  'createdByActive': instance.createdByActive,
  'createdAt': formatDateTime(instance.createdAt),
  'updatedAt': formatDateTime(instance.updatedAt),
};

_DiaryPage _$DiaryPageFromJson(Map<String, dynamic> json) => _DiaryPage(
  list: (json['list'] as List<dynamic>)
      .map((e) => Diary.fromJson(e as Map<String, dynamic>))
      .toList(),
  total: (json['total'] as num).toInt(),
  page: (json['page'] as num).toInt(),
  size: (json['size'] as num).toInt(),
);

Map<String, dynamic> _$DiaryPageToJson(_DiaryPage instance) =>
    <String, dynamic>{
      'list': instance.list.map((e) => e.toJson()).toList(),
      'total': instance.total,
      'page': instance.page,
      'size': instance.size,
    };
