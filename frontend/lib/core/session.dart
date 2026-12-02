import 'package:flutter/foundation.dart';

import '../data/local/secure_store.dart';
import '../data/models/models.dart';

/// 路由守卫依赖的最小会话状态。
@immutable
class SessionState {
  const SessionState({
    required this.hasToken,
    this.userId,
    this.familyId,
  });

  static const anonymous = SessionState(hasToken: false);

  final bool hasToken;
  final int? userId;
  final int? familyId;

  bool get hasFamily => familyId != null;
}

class SessionController extends ChangeNotifier {
  SessionController({
    required this._store,
    required SessionSnapshot initial,
  })  :
        _state = SessionState(
          hasToken: initial.hasToken,
          userId: initial.userId,
          familyId: initial.familyId,
        );

  final SecureStore _store;
  SessionState _state;

  SessionState get state => _state;

  Future<void> applyLogin(LoginResult result) async {
    await _store.saveLogin(result);
    _state = SessionState(
      hasToken: true,
      userId: result.user.id,
      familyId: result.family?.id,
    );
    notifyListeners();
  }

  Future<void> updateFamily(int? familyId) async {
    await _store.writeFamilyId(familyId);
    _state = SessionState(
      hasToken: _state.hasToken,
      userId: _state.userId,
      familyId: familyId,
    );
    notifyListeners();
  }

  /// 刷新失败或登出时清空本地会话。
  Future<void> expire() async {
    await _store.clear();
    _state = SessionState.anonymous;
    notifyListeners();
  }

  Future<void> logout() => expire();
}
