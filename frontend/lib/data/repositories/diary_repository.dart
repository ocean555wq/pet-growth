import '../../core/api_client.dart';
import '../../core/api_path.dart';
import '../../core/result.dart';
import '../models/models.dart';
import 'repository_support.dart';

abstract class DiaryRepository {
  Future<Result<DiaryPage>> list(int petId, {int page, int size});

  Future<Result<Diary>> create(int petId, String content);

  Future<Result<Diary>> detail(int diaryId);

  Future<Result<Diary>> update(int diaryId, String content);

  Future<Result<bool>> delete(int diaryId);
}

class RemoteDiaryRepository implements DiaryRepository {
  RemoteDiaryRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<DiaryPage>> list(int petId, {int page = 1, int size = 20}) =>
      guard(() async {
        final data = await _client.get(
          ApiPath.petDiaries(petId),
          query: <String, dynamic>{
            'page': page,
            'size': size,
            'sort': ApiPath.diaryDefaultSort,
          },
        );
        return DiaryPage.fromJson(asMap(data));
      });

  @override
  Future<Result<Diary>> create(int petId, String content) => guard(() async {
        final data = await _client.post(
          ApiPath.diaries,
          data: <String, dynamic>{'petId': petId, 'content': content},
        );
        return Diary.fromJson(asMap(data));
      });

  @override
  Future<Result<Diary>> detail(int diaryId) => guard(() async {
        final data = await _client.get(ApiPath.diary(diaryId));
        return Diary.fromJson(asMap(data));
      });

  @override
  Future<Result<Diary>> update(int diaryId, String content) =>
      guard(() async {
        final data = await _client.patch(
          ApiPath.diary(diaryId),
          data: <String, dynamic>{'content': content},
        );
        return Diary.fromJson(asMap(data));
      });

  @override
  Future<Result<bool>> delete(int diaryId) => guard(() async {
        await _client.delete(ApiPath.diary(diaryId));
        return true;
      });
}
