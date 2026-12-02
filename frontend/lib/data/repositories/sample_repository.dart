import '../../core/api_client.dart';
import '../../core/api_path.dart';
import '../../core/result.dart';
import '../models/models.dart';
import 'repository_support.dart';

abstract class SampleRepository {
  Future<Result<SamplePage>> list(int petId, {int page, int size});

  Future<Result<PetSample>> add(int petId, int photoId);

  Future<Result<bool>> remove(int sampleId);
}

class RemoteSampleRepository implements SampleRepository {
  RemoteSampleRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<SamplePage>> list(int petId, {int page = 1, int size = 20}) =>
      guard(() async {
        final data = await _client.get(
          ApiPath.petSamples(petId),
          query: <String, dynamic>{
            'page': page,
            'size': size,
            'sort': ApiPath.sampleDefaultSort,
          },
        );
        return SamplePage.fromJson(asMap(data));
      });

  @override
  Future<Result<PetSample>> add(int petId, int photoId) => guard(() async {
        final data = await _client.post(
          ApiPath.petSamples(petId),
          data: <String, dynamic>{'photoId': photoId},
        );
        return PetSample.fromJson(asMap(data));
      });

  @override
  Future<Result<bool>> remove(int sampleId) => guard(() async {
        await _client.delete(ApiPath.sample(sampleId));
        return true;
      });
}
