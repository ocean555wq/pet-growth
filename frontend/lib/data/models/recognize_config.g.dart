// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recognize_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RecognizeConfig _$RecognizeConfigFromJson(Map<String, dynamic> json) =>
    _RecognizeConfig(
      modelVersion: json['modelVersion'] as String,
      sampleMinCount: (json['sampleMinCount'] as num).toInt(),
      threshold: (json['threshold'] as num).toDouble(),
      diffThreshold: (json['diffThreshold'] as num).toDouble(),
      candidateLimit: (json['candidateLimit'] as num).toInt(),
    );

Map<String, dynamic> _$RecognizeConfigToJson(_RecognizeConfig instance) =>
    <String, dynamic>{
      'modelVersion': instance.modelVersion,
      'sampleMinCount': instance.sampleMinCount,
      'threshold': instance.threshold,
      'diffThreshold': instance.diffThreshold,
      'candidateLimit': instance.candidateLimit,
    };
