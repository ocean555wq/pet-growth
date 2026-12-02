import '../../core/api_client.dart';
import '../../core/api_path.dart';
import '../../core/result.dart';
import '../models/models.dart';
import 'repository_support.dart';

abstract class AuthRepository {
  Future<Result<LoginResult>> login({
    required String account,
    required String password,
  });

  Future<Result<LoginResult>> register({
    required String account,
    required String password,
    String? nickname,
  });

  Future<Result<bool>> logout(String refreshToken);
}

class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this._client);

  final ApiClient _client;

  @override
  Future<Result<LoginResult>> login({
    required String account,
    required String password,
  }) =>
      guard(() async {
        final data = await _client.post(
          ApiPath.login,
          data: <String, dynamic>{'account': account, 'password': password},
        );
        return LoginResult.fromJson(asMap(data));
      });

  @override
  Future<Result<LoginResult>> register({
    required String account,
    required String password,
    String? nickname,
  }) =>
      guard(() async {
        final data = await _client.post(
          ApiPath.register,
          data: <String, dynamic>{
            'account': account,
            'password': password,
            if (nickname != null && nickname.isNotEmpty) 'nickname': nickname,
          },
        );
        return LoginResult.fromJson(asMap(data));
      });

  @override
  Future<Result<bool>> logout(String refreshToken) => guard(() async {
        await _client.post(
          ApiPath.logout,
          data: <String, dynamic>{'refreshToken': refreshToken},
        );
        return true;
      });
}
