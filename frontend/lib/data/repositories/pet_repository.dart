import '../../core/api_client.dart';
import '../../core/api_path.dart';
import '../../core/result.dart';
import '../models/json_converters.dart';
import '../models/models.dart';
import 'repository_support.dart';

abstract class PetRepository {
  Future<Result<List<Pet>>> list();

  Future<Result<Pet>> create({
    required String name,
    required String type,
    String? breed,
    DateTime? birthDate,
    String? note,
  });

  Future<Result<Pet>> detail(int petId);

  Future<Result<Pet>> update(int petId, Map<String, dynamic> changes);
}

class RemotePetRepository implements PetRepository {
  RemotePetRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<Pet>>> list() => guard(() async {
        final data = await _client.get(ApiPath.pets);
        return asList(data).map((item) => Pet.fromJson(asMap(item))).toList();
      });

  @override
  Future<Result<Pet>> create({
    required String name,
    required String type,
    String? breed,
    DateTime? birthDate,
    String? note,
  }) =>
      guard(() async {
        final data = await _client.post(
          ApiPath.pets,
          data: <String, dynamic>{
            'name': name,
            'type': type,
            if (breed != null && breed.isNotEmpty) 'breed': breed,
            if (birthDate != null) 'birthDate': formatDate(birthDate),
            if (note != null && note.isNotEmpty) 'note': note,
          },
        );
        return Pet.fromJson(asMap(data));
      });

  @override
  Future<Result<Pet>> detail(int petId) => guard(() async {
        final data = await _client.get(ApiPath.pet(petId));
        return Pet.fromJson(asMap(data));
      });

  @override
  Future<Result<Pet>> update(int petId, Map<String, dynamic> changes) =>
      guard(() async {
        final data = await _client.patch(
          ApiPath.pet(petId),
          data: changes,
        );
        return Pet.fromJson(asMap(data));
      });
}
