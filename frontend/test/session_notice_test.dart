import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_growth_app/app/providers.dart';
import 'package:pet_growth_app/core/api_client.dart';
import 'package:pet_growth_app/core/api_exception.dart';
import 'package:pet_growth_app/core/api_path.dart';
import 'package:pet_growth_app/core/error_code.dart';
import 'package:pet_growth_app/core/mock/mock_control.dart';
import 'package:pet_growth_app/core/mock/mock_interceptor.dart';
import 'package:pet_growth_app/core/mock/mock_store.dart';
import 'package:pet_growth_app/data/local/secure_store.dart';
import 'package:pet_growth_app/data/models/models.dart';

/// 内存版会话存储，避免 flutter_secure_storage 的平台依赖。
class _MemorySecureStore extends SecureStore {
  String? accessToken;
  String? refreshToken;
  int? userId;
  int? familyId;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<SessionSnapshot> readSessionSnapshot() async => SessionSnapshot(
        hasToken: accessToken != null && accessToken!.isNotEmpty,
        userId: userId,
        familyId: familyId,
      );

  @override
  Future<void> saveLogin(LoginResult result) async {
    accessToken = result.accessToken;
    refreshToken = result.refreshToken;
    userId = result.user.id;
    familyId = result.family?.id;
  }

  @override
  Future<void> writeTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> writeFamilyId(int? value) async {
    familyId = value;
  }

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
    userId = null;
    familyId = null;
  }
}

void main() {
  late MockStore mockStore;

  setUp(() {
    MockControl.resetForTest();
    mockStore = MockStore.forTest(seed: 7);
    MockInterceptor.storeOverride = mockStore;
  });

  tearDown(() {
    MockInterceptor.storeOverride = null;
  });

  ProviderContainer buildContainer(_MemorySecureStore store) {
    final container = ProviderContainer(
      overrides: <Override>[
        secureStoreProvider.overrideWithValue(store),
        initialSessionProvider.overrideWithValue(SessionSnapshot.empty),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> login(
    ProviderContainer container,
    String account,
  ) async {
    final result = await container.read(authRepositoryProvider).login(
          account: account,
          password: 'abc12345',
        );
    await container.read(sessionControllerProvider).applyLogin(
          result.requireData(),
        );
  }

  /// 以管理员身份登录的独立客户端，用于触发家庭级变更。
  Future<ApiClient> adminClient() async {
    final store = _MemorySecureStore();
    final client = ApiClient(
      baseUrl: 'http://10.0.2.2:8080',
      store: store,
      useMock: true,
      onAuthLost: (_) async {},
      onFamilyLost: (_) async {},
    );
    final data = await client.post(
      ApiPath.login,
      data: <String, dynamic>{
        'account': '13800001111',
        'password': 'abc12345',
      },
    ) as Map<String, dynamic>;
    store.accessToken = data['accessToken'] as String;
    store.refreshToken = data['refreshToken'] as String;
    return client;
  }

  test('F-4 10004 写入停用提示并清空会话', () async {
    final store = _MemorySecureStore();
    final container = buildContainer(store);
    await login(container, '13800001111');
    expect(container.read(sessionControllerProvider).state.hasToken, isTrue);

    mockStore.disableUserForTest(1);
    await expectLater(
      container.read(apiClientProvider).get(ApiPath.pets),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', ErrorCode.accountDisabled)),
    );

    expect(container.read(sessionNoticeProvider), '账号已停用，已退出登录');
    expect(container.read(sessionControllerProvider).state.hasToken, isFalse);
    expect(store.accessToken, isNull);
    expect(store.refreshToken, isNull);
  });

  test('F-4 20008 写入被移出提示、清家庭但保留令牌', () async {
    final store = _MemorySecureStore();
    final container = buildContainer(store);
    await login(container, '13900002222');
    expect(container.read(sessionControllerProvider).state.familyId, 10);

    final admin = await adminClient();
    await admin.delete(ApiPath.familyMember(2));

    await expectLater(
      container.read(apiClientProvider).get(ApiPath.pets),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', ErrorCode.noFamily)),
    );

    expect(container.read(sessionNoticeProvider), '你已被移出或已退出家庭');
    final state = container.read(sessionControllerProvider).state;
    expect(state.hasToken, isTrue);
    expect(state.familyId, isNull);
    expect(store.accessToken, isNotNull);
    expect(store.familyId, isNull);
  });

  test('F-4 20007 写入解散提示、清家庭但保留令牌', () async {
    final store = _MemorySecureStore();
    final container = buildContainer(store);
    await login(container, '13900002222');

    final admin = await adminClient();
    await admin.post(
      ApiPath.familyDissolve,
      data: <String, dynamic>{'confirmName': '小院一家'},
    );

    await expectLater(
      container.read(apiClientProvider).get(ApiPath.pets),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', ErrorCode.familyDissolved)),
    );

    expect(container.read(sessionNoticeProvider), '家庭已解散，已退出家庭');
    final state = container.read(sessionControllerProvider).state;
    expect(state.hasToken, isTrue);
    expect(state.familyId, isNull);
    expect(store.accessToken, isNotNull);
  });
}
