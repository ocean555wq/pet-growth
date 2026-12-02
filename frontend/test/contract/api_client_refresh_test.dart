import 'package:flutter_test/flutter_test.dart';
import 'package:pet_growth_app/core/api_client.dart';
import 'package:pet_growth_app/core/api_exception.dart';
import 'package:pet_growth_app/core/api_path.dart';
import 'package:pet_growth_app/core/error_code.dart';
import 'package:pet_growth_app/core/mock/mock_control.dart';
import 'package:pet_growth_app/core/mock/mock_interceptor.dart';
import 'package:pet_growth_app/core/mock/mock_store.dart';
import 'package:pet_growth_app/data/local/secure_store.dart';

/// 内存版会话存储，避免 flutter_secure_storage 的平台依赖。
class _MemorySecureStore extends SecureStore {
  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> writeTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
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

  ApiClient createClient(
    _MemorySecureStore store, {
    void Function(int? code)? onAuthLost,
    void Function(int code)? onFamilyLost,
  }) {
    return ApiClient(
      baseUrl: 'http://10.0.2.2:8080',
      store: store,
      onAuthLost: (code) async => onAuthLost?.call(code),
      onFamilyLost: (code) async => onFamilyLost?.call(code),
      useMock: true,
    );
  }

  Future<({String access, String refresh})> loginAs(
    ApiClient client,
    String account, {
    String password = 'abc12345',
  }) async {
    final data = await client.post(
      ApiPath.login,
      data: <String, dynamic>{
        'account': account,
        'password': password,
      },
    ) as Map<String, dynamic>;
    return (
      access: data['accessToken'] as String,
      refresh: data['refreshToken'] as String,
    );
  }

  Future<({String access, String refresh})> login(ApiClient client) =>
      loginAs(client, '13800001111');

  test('401 后经 Mock 刷新并重放成功（回归：refreshDio 必须挂 Mock）', () async {
    final store = _MemorySecureStore();
    var authLost = 0;
    final client = createClient(store, onAuthLost: (_) => authLost++);

    final tokens = await login(client);
    store.accessToken = tokens.access;
    store.refreshToken = tokens.refresh;

    MockControl.expireAccessOnce();
    final pets = await client.get(ApiPath.pets) as List<dynamic>;

    expect(pets, hasLength(2));
    expect(store.accessToken, isNot(equals(tokens.access)));
    expect(store.refreshToken, isNot(equals(tokens.refresh)));
    expect(authLost, 0, reason: '刷新成功不应清会话');
  });

  test('刷新失败时清空会话并通知 onAuthLost', () async {
    final store = _MemorySecureStore();
    var authLost = 0;
    int? authLostCode;
    final client = createClient(store, onAuthLost: (code) {
      authLost++;
      authLostCode = code;
    });

    final tokens = await login(client);
    store.accessToken = tokens.access;
    store.refreshToken = 'invalid-refresh-token';

    MockControl.expireAccessOnce();
    await expectLater(
      client.get(ApiPath.pets),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', ErrorCode.tokenInvalid)),
    );

    expect(authLost, 1);
    expect(authLostCode, isNull, reason: '刷新失败不属于 10004，不写失效提示');
    expect(store.accessToken, isNull);
    expect(store.refreshToken, isNull);
  });

  test('并发 3 个 401 只触发一次刷新（单飞）', () async {
    MockControl.useFixedDelay(Duration.zero);
    final store = _MemorySecureStore();
    var authLost = 0;
    final client = createClient(store, onAuthLost: (_) => authLost++);

    final tokens = await login(client);
    store.accessToken = 'expired.token.value';
    store.refreshToken = tokens.refresh;

    final results = await Future.wait(<Future<dynamic>>[
      client.get(ApiPath.pets),
      client.get(ApiPath.pets),
      client.get(ApiPath.pets),
    ]);

    for (final result in results) {
      expect(result, hasLength(2));
    }
    expect(MockControl.refreshCount, 1, reason: '并发 401 应共享同一次刷新');
    expect(authLost, 0);
    expect(store.accessToken, isNot(equals('expired.token.value')));
  });

  test('10004 清空会话并通知 onAuthLost', () async {
    final store = _MemorySecureStore();
    var authLost = 0;
    int? authLostCode;
    final client = createClient(store, onAuthLost: (code) {
      authLost++;
      authLostCode = code;
    });

    final registered = await client.post(
      ApiPath.register,
      data: <String, dynamic>{
        'account': '13700001234',
        'password': 'abc12345',
        'nickname': '停用测试',
      },
    ) as Map<String, dynamic>;
    store.accessToken = registered['accessToken'] as String;
    store.refreshToken = registered['refreshToken'] as String;
    final userId = (registered['user'] as Map)['id'] as int;
    mockStore.disableUserForTest(userId);

    await expectLater(
      client.get(ApiPath.pets),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', ErrorCode.accountDisabled)),
    );

    expect(authLost, 1);
    expect(authLostCode, ErrorCode.accountDisabled);
    expect(store.accessToken, isNull);
    expect(store.refreshToken, isNull);
  });

  test('20007 触发 onFamilyLost 且保留会话令牌', () async {
    final store = _MemorySecureStore();
    var authLost = 0;
    var familyLost = 0;
    int? familyLostCode;
    final client = createClient(
      store,
      onAuthLost: (_) => authLost++,
      onFamilyLost: (code) {
        familyLost++;
        familyLostCode = code;
      },
    );

    final tokens = await login(client);
    store.accessToken = tokens.access;
    store.refreshToken = tokens.refresh;

    await client.post(
      ApiPath.familyDissolve,
      data: <String, dynamic>{'confirmName': '小院一家'},
    );

    await expectLater(
      client.get(ApiPath.pets),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', ErrorCode.familyDissolved)),
    );

    expect(familyLost, 1);
    expect(familyLostCode, ErrorCode.familyDissolved);
    expect(authLost, 0);
    expect(store.accessToken, tokens.access);
    expect(store.refreshToken, tokens.refresh);
  });

  test('20008 触发 onFamilyLost 且保留会话令牌', () async {
    final adminStore = _MemorySecureStore();
    final memberStore = _MemorySecureStore();
    var memberFamilyLost = 0;
    int? memberFamilyLostCode;
    final admin = createClient(adminStore, onAuthLost: (_) {});
    final member = createClient(
      memberStore,
      onAuthLost: (_) {},
      onFamilyLost: (code) {
        memberFamilyLost++;
        memberFamilyLostCode = code;
      },
    );

    final adminTokens = await login(admin);
    adminStore.accessToken = adminTokens.access;
    adminStore.refreshToken = adminTokens.refresh;
    final memberTokens = await loginAs(member, '13900002222');
    memberStore.accessToken = memberTokens.access;
    memberStore.refreshToken = memberTokens.refresh;

    await admin.delete(ApiPath.familyMember(2));

    await expectLater(
      member.get(ApiPath.pets),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', ErrorCode.noFamily)),
    );

    expect(memberFamilyLost, 1);
    expect(memberFamilyLostCode, ErrorCode.noFamily);
    expect(memberStore.accessToken, memberTokens.access);
    expect(memberStore.refreshToken, memberTokens.refresh);
  });
}
