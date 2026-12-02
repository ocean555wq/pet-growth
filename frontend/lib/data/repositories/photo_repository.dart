import 'package:dio/dio.dart';

import '../../core/api_client.dart';
import '../../core/api_path.dart';
import '../../core/result.dart';
import '../models/json_converters.dart';
import '../models/models.dart';
import 'repository_support.dart';

abstract class PhotoRepository {
  Future<Result<PhotoPage>> timeline(
    int petId, {
    int page,
    int size,
    String sort,
  });

  Future<Result<Photo>> upload({
    required String filePath,
    required int petId,
    required DateTime shotDate,
    required String clientRequestId,
    String? description,
  });

  Future<Result<Photo>> detail(int photoId);

  Future<Result<Photo>> update(int photoId, Map<String, dynamic> changes);

  Future<Result<bool>> delete(int photoId);
}

class RemotePhotoRepository implements PhotoRepository {
  RemotePhotoRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<PhotoPage>> timeline(
    int petId, {
    int page = 1,
    int size = 20,
    String sort = ApiPath.photoDefaultSort,
  }) =>
      guard(() async {
        final data = await _client.get(
          ApiPath.petPhotos(petId),
          query: <String, dynamic>{
            'page': page,
            'size': size,
            'sort': sort,
          },
        );
        return PhotoPage.fromJson(asMap(data));
      });

  @override
  Future<Result<Photo>> upload({
    required String filePath,
    required int petId,
    required DateTime shotDate,
    required String clientRequestId,
    String? description,
  }) =>
      guard(() async {
        final form = FormData.fromMap(<String, dynamic>{
          'file': await MultipartFile.fromFile(filePath),
          'petId': petId.toString(),
          'shotDate': formatDate(shotDate),
          'clientRequestId': clientRequestId,
          if (description != null && description.isNotEmpty)
            'description': description,
        });
        final data = await _client.upload(ApiPath.photos, form);
        return Photo.fromJson(asMap(data));
      });

  @override
  Future<Result<Photo>> detail(int photoId) => guard(() async {
        final data = await _client.get(ApiPath.photo(photoId));
        return Photo.fromJson(asMap(data));
      });

  @override
  Future<Result<Photo>> update(int photoId, Map<String, dynamic> changes) =>
      guard(() async {
        final data = await _client.patch(
          ApiPath.photo(photoId),
          data: changes,
        );
        return Photo.fromJson(asMap(data));
      });

  @override
  Future<Result<bool>> delete(int photoId) => guard(() async {
        await _client.delete(ApiPath.photo(photoId));
        return true;
      });
}
