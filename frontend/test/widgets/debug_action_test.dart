import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_growth_app/app/providers.dart';
import 'package:pet_growth_app/core/result.dart';
import 'package:pet_growth_app/core/session.dart';
import 'package:pet_growth_app/data/local/secure_store.dart';
import 'package:pet_growth_app/data/models/models.dart';
import 'package:pet_growth_app/data/repositories/auth_repository.dart';
import 'package:pet_growth_app/features/debug/debug_page.dart';

/// 回归 C-R2：动作抛异常时 `_run` 必须复位 busy 并提示「操作异常」，
/// 不能把调试面板所有按钮永久锁死。
class _ThrowingAuthRepository implements AuthRepository {
  @override
  Future<Result<LoginResult>> login({
    required String account,
    required String password,
  }) async {
    throw StateError('boom');
  }

  @override
  Future<Result<LoginResult>> register({
    required String account,
    required String password,
    String? nickname,
  }) =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> logout(String refreshToken) =>
      throw UnimplementedError();
}

class _MemorySecureStore extends SecureStore {
  @override
  Future<String?> readAccessToken() async => null;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> writeTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}

  @override
  Future<void> writeFamilyId(int? familyId) async {}

  @override
  Future<void> clear() async {}
}

void main() {
  testWidgets('动作抛异常后提示「操作异常」，下一个动作仍可执行', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          authRepositoryProvider.overrideWithValue(_ThrowingAuthRepository()),
          sessionControllerProvider.overrideWith(
            (ref) => SessionController(
              store: _MemorySecureStore(),
              initial: SessionSnapshot.empty,
            ),
          ),
        ],
        child: const MaterialApp(home: DebugPage()),
      ),
    );

    await tester.tap(find.text('错误密码登录'));
    await tester.pump();
    expect(find.textContaining('操作异常'), findsOneWidget);

    // 动作抛异常后 busy 必须复位：下一个动作的 onTap 恢复非空（busy 时全部为 null）。
    await tester.scrollUntilVisible(find.text('登出并清空本地会话'), 120);
    final logoutTile = tester.widget<ListTile>(
      find.widgetWithText(ListTile, '登出并清空本地会话'),
    );
    expect(logoutTile.onTap, isNotNull);
    expect(tester.takeException(), isNull);
  });
}
