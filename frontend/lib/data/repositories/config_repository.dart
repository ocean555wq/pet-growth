import '../../core/api_client.dart';
import '../../core/api_path.dart';
import '../../core/result.dart';
import '../models/models.dart';
import 'repository_support.dart';

abstract class ConfigRepository {
  Future<Result<RecognizeConfig>> recognize();
}

class RemoteConfigRepository implements ConfigRepository {
  RemoteConfigRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<RecognizeConfig>> recognize() => guard(() async {
        final data = await _client.get(ApiPath.recognizeConfig);
        return RecognizeConfig.fromJson(asMap(data));
      });
}
