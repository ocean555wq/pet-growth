import 'package:freezed_annotation/freezed_annotation.dart';

part 'recognize_config.freezed.dart';
part 'recognize_config.g.dart';

@freezed
abstract class RecognizeConfig with _$RecognizeConfig {
  const factory RecognizeConfig({
    required String modelVersion,
    required int sampleMinCount,
    required double threshold,
    required double diffThreshold,
    required int candidateLimit,
  }) = _RecognizeConfig;

  factory RecognizeConfig.fromJson(Map<String, dynamic> json) =>
      _$RecognizeConfigFromJson(json);
}
