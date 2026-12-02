import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/models.dart';

/// 会话快照，供启动时恢复路由守卫状态。
class SessionSnapshot {
  const SessionSnapshot({
    required this.hasToken,
    this.userId,
    this.familyId,
  });

  static const empty = SessionSnapshot(hasToken: false);

  final bool hasToken;
  final int? userId;
  final int? familyId;
}

/// flutter_secure_storage 的薄封装，key 名与契约保持一致。
class SecureStore {
  SecureStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyFamilyId = 'family_id';

  final FlutterSecureStorage _storage;

  Future<String?> readAccessToken() => _storage.read(key: keyAccessToken);

  Future<String?> readRefreshToken() => _storage.read(key: keyRefreshToken);

  Future<SessionSnapshot> readSessionSnapshot() async {
    final token = await readAccessToken();
    final userId = int.tryParse(await _storage.read(key: keyUserId) ?? '');
    final familyId = int.tryParse(await _storage.read(key: keyFamilyId) ?? '');
    return SessionSnapshot(
      hasToken: token != null && token.isNotEmpty,
      userId: userId,
      familyId: familyId,
    );
  }

  Future<void> saveLogin(LoginResult result) async {
    await _storage.write(key: keyAccessToken, value: result.accessToken);
    await _storage.write(key: keyRefreshToken, value: result.refreshToken);
    await _storage.write(key: keyUserId, value: result.user.id.toString());
    final familyId = result.family?.id;
    if (familyId == null) {
      await _storage.delete(key: keyFamilyId);
    } else {
      await _storage.write(key: keyFamilyId, value: familyId.toString());
    }
  }

  Future<void> writeTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: keyAccessToken, value: accessToken);
    await _storage.write(key: keyRefreshToken, value: refreshToken);
  }

  Future<void> writeFamilyId(int? familyId) async {
    if (familyId == null) {
      await _storage.delete(key: keyFamilyId);
    } else {
      await _storage.write(key: keyFamilyId, value: familyId.toString());
    }
  }

  Future<void> clear() async {
    await _storage.delete(key: keyAccessToken);
    await _storage.delete(key: keyRefreshToken);
    await _storage.delete(key: keyUserId);
    await _storage.delete(key: keyFamilyId);
  }
}
