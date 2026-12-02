import '../../core/api_client.dart';
import '../../core/api_exception.dart';
import '../../core/api_path.dart';
import '../../core/error_code.dart';
import '../../core/result.dart';
import '../models/models.dart';
import 'repository_support.dart';

abstract class FamilyRepository {
  Future<Result<FamilyCurrent?>> current();

  Future<Result<Family>> create(String name);

  Future<Result<JoinFamilyResult>> join(String inviteCode);

  Future<Result<InviteCode>> regenerateInviteCode();

  Future<Result<bool>> removeMember(int userId);

  Future<Result<TransferResult>> transferAdmin(int userId);

  Future<Result<bool>> leave();

  Future<Result<bool>> dissolve(String confirmName);
}

class RemoteFamilyRepository implements FamilyRepository {
  RemoteFamilyRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<FamilyCurrent?>> current() async {
    try {
      final data = await _client.get(ApiPath.familyCurrent);
      return Result.success(FamilyCurrent.fromJson(asMap(data)));
    } on ApiException catch (error) {
      if (error.code == ErrorCode.noFamily) return Result.success(null);
      return Result.failure(error);
    }
  }

  @override
  Future<Result<Family>> create(String name) => guard(() async {
        final data = await _client.post(
          ApiPath.families,
          data: <String, dynamic>{'name': name},
        );
        return Family.fromJson(asMap(data));
      });

  @override
  Future<Result<JoinFamilyResult>> join(String inviteCode) =>
      guard(() async {
        final data = await _client.post(
          ApiPath.familyJoin,
          data: <String, dynamic>{'inviteCode': inviteCode},
        );
        return JoinFamilyResult.fromJson(asMap(data));
      });

  @override
  Future<Result<InviteCode>> regenerateInviteCode() => guard(() async {
        final data = await _client.post(ApiPath.inviteCode);
        return InviteCode.fromJson(asMap(data));
      });

  @override
  Future<Result<bool>> removeMember(int userId) => guard(() async {
        await _client.delete(ApiPath.familyMember(userId));
        return true;
      });

  @override
  Future<Result<TransferResult>> transferAdmin(int userId) =>
      guard(() async {
        final data = await _client.post(ApiPath.familyMemberTransfer(userId));
        return TransferResult.fromJson(asMap(data));
      });

  @override
  Future<Result<bool>> leave() => guard(() async {
        await _client.post(ApiPath.familyLeave);
        return true;
      });

  @override
  Future<Result<bool>> dissolve(String confirmName) => guard(() async {
        await _client.post(
          ApiPath.familyDissolve,
          data: <String, dynamic>{'confirmName': confirmName},
        );
        return true;
      });
}
