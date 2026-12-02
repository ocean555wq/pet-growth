import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pet_growth_app/app/providers.dart';
import 'package:pet_growth_app/app/router.dart';
import 'package:pet_growth_app/core/api_exception.dart';
import 'package:pet_growth_app/core/error_code.dart';
import 'package:pet_growth_app/core/result.dart';
import 'package:pet_growth_app/data/local/secure_store.dart';
import 'package:pet_growth_app/data/models/models.dart';
import 'package:pet_growth_app/data/repositories/auth_repository.dart';
import 'package:pet_growth_app/data/repositories/family_repository.dart';
import 'package:pet_growth_app/data/repositories/pet_repository.dart';
import 'package:pet_growth_app/features/album/album_data.dart';

class _FakeSecureStore extends SecureStore {
  LoginResult? savedLogin;
  int? familyId;
  bool cleared = false;

  @override
  Future<void> saveLogin(LoginResult result) async {
    savedLogin = result;
    familyId = result.family?.id;
  }

  @override
  Future<void> writeFamilyId(int? value) async {
    familyId = value;
  }

  @override
  Future<void> clear() async {
    cleared = true;
    familyId = null;
  }

  @override
  Future<String?> readRefreshToken() async => 'refresh-token';
}

class _FakeAuthRepository implements AuthRepository {
  Result<LoginResult>? loginResult;
  Result<LoginResult>? registerResult;
  int loginCalls = 0;
  int registerCalls = 0;
  String? lastAccount;
  String? lastNickname;

  @override
  Future<Result<LoginResult>> login({
    required String account,
    required String password,
  }) async {
    loginCalls++;
    lastAccount = account;
    return loginResult ??
        Result.failure(const ApiException(code: ErrorCode.badCredentials));
  }

  @override
  Future<Result<LoginResult>> register({
    required String account,
    required String password,
    String? nickname,
  }) async {
    registerCalls++;
    lastAccount = account;
    lastNickname = nickname;
    return registerResult ??
        Result.failure(const ApiException(code: ErrorCode.paramInvalid));
  }

  @override
  Future<Result<bool>> logout(String refreshToken) async =>
      Result.success(true);
}

class _FakeFamilyRepository implements FamilyRepository {
  _FakeFamilyRepository({Result<FamilyCurrent?>? current})
      : currentResult = current ??
            Result.failure(const ApiException(code: ErrorCode.noFamily));

  Result<FamilyCurrent?> currentResult;
  Result<Family>? createResult;
  Result<JoinFamilyResult>? joinResult;
  int createCalls = 0;
  int joinCalls = 0;
  String? lastName;
  String? lastInviteCode;

  @override
  Future<Result<FamilyCurrent?>> current() async => currentResult;

  @override
  Future<Result<Family>> create(String name) async {
    createCalls++;
    lastName = name;
    return createResult ??
        Result.failure(const ApiException(code: ErrorCode.paramInvalid));
  }

  @override
  Future<Result<JoinFamilyResult>> join(String inviteCode) async {
    joinCalls++;
    lastInviteCode = inviteCode;
    return joinResult ??
        Result.failure(const ApiException(code: ErrorCode.inviteInvalid));
  }

  @override
  Future<Result<InviteCode>> regenerateInviteCode() async =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> removeMember(int userId) async =>
      throw UnimplementedError();

  @override
  Future<Result<TransferResult>> transferAdmin(int userId) async =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> leave() async => throw UnimplementedError();

  @override
  Future<Result<bool>> dissolve(String confirmName) async =>
      throw UnimplementedError();
}

class _FakePetRepository implements PetRepository {
  @override
  Future<Result<List<Pet>>> list() async => Result.success(const <Pet>[]);

  @override
  Future<Result<Pet>> detail(int petId) async =>
      Result.failure(const ApiException(code: ErrorCode.petNotFound));

  @override
  Future<Result<Pet>> create({
    required String name,
    required String type,
    String? breed,
    DateTime? birthDate,
    String? note,
  }) async =>
      throw UnimplementedError();

  @override
  Future<Result<Pet>> update(int petId, Map<String, dynamic> changes) async =>
      throw UnimplementedError();
}

User _user({int id = 5, String account = '13900002222'}) => User(
      id: id,
      account: account,
      nickname: '阿May',
      status: 1,
      createdAt: DateTime(2026, 12, 1, 9),
    );

LoginResult _loginResult({int? familyId, String familyName = '小院一家'}) =>
    LoginResult(
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      tokenType: 'Bearer',
      expiresIn: 1800,
      user: _user(),
      family: familyId == null
          ? null
          : FamilyBrief(id: familyId, name: familyName, myRole: 'ADMIN'),
    );

Family _family(int id, String name) => Family(
      id: id,
      name: name,
      status: 1,
      myRole: 'ADMIN',
      inviteExpiresAt: DateTime(2026, 12, 8),
      inviteRemainingUses: 5,
      createdAt: DateTime(2026, 11, 1, 9),
    );

FamilyCurrent _current(int id, String name) => FamilyCurrent(
      family: _family(id, name),
      myRole: 'ADMIN',
      myUserId: 5,
      members: <Member>[
        Member(
          userId: 5,
          account: '13900002222',
          displayName: '阿May',
          role: 'ADMIN',
          joinedAt: DateTime(2026, 12, 1, 9),
          isMe: true,
        ),
      ],
    );

class _FakeUploadFileStore implements UploadFileStore {
  int clearAllCalls = 0;

  @override
  Future<String> stage(PickedImage image) => throw UnimplementedError();

  @override
  Future<void> discard(String path) async {}

  @override
  Future<int> sizeInBytes() async => 0;

  @override
  Future<void> clearAll() async {
    clearAllCalls++;
  }
}

class _AppHandle {
  _AppHandle({
    required this.container,
    required this.router,
    required this.widget,
    required this.store,
    required this.auth,
    required this.family,
    required this.uploadStore,
  });

  final ProviderContainer container;
  final GoRouter router;
  final Widget widget;
  final _FakeSecureStore store;
  final _FakeAuthRepository auth;
  final _FakeFamilyRepository family;
  final _FakeUploadFileStore uploadStore;

  String get location =>
      router.routerDelegate.currentConfiguration.uri.toString();
}

_AppHandle _buildApp({
  bool hasToken = false,
  int? familyId,
  Result<LoginResult>? loginResult,
  Result<LoginResult>? registerResult,
  Result<Family>? createResult,
  Result<JoinFamilyResult>? joinResult,
  Result<FamilyCurrent?>? currentResult,
}) {
  final store = _FakeSecureStore();
  final auth = _FakeAuthRepository()
    ..loginResult = loginResult
    ..registerResult = registerResult;
  final family = _FakeFamilyRepository(current: currentResult)
    ..createResult = createResult
    ..joinResult = joinResult;
  final uploadStore = _FakeUploadFileStore();
  final container = ProviderContainer(
    overrides: <Override>[
      initialSessionProvider.overrideWithValue(
        SessionSnapshot(
          hasToken: hasToken,
          userId: hasToken ? 5 : null,
          familyId: familyId,
        ),
      ),
      secureStoreProvider.overrideWithValue(store),
      authRepositoryProvider.overrideWithValue(auth),
      familyRepositoryProvider.overrideWithValue(family),
      petRepositoryProvider.overrideWithValue(_FakePetRepository()),
      uploadFileStoreProvider.overrideWithValue(uploadStore),
    ],
  );
  final router = AppRouter.create(container.read(sessionControllerProvider));
  final widget = UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(routerConfig: router),
  );
  return _AppHandle(
    container: container,
    router: router,
    widget: widget,
    store: store,
    auth: auth,
    family: family,
    uploadStore: uploadStore,
  );
}

void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('FIG.01 空账号密码阻断提交并提示', (tester) async {
    _useTallView(tester);
    final app = _buildApp();
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('请输入账号'), findsOneWidget);
    expect(find.text('请输入密码'), findsOneWidget);
    expect(app.auth.loginCalls, 0);
  });

  testWidgets('FIG.01 错误账号只显示 userMessage', (tester) async {
    _useTallView(tester);
    final app = _buildApp(
      loginResult: Result.failure(
        const ApiException(code: ErrorCode.badCredentials),
      ),
    );
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login-account')),
      '13900002222',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'wrong1234',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login-error')), findsOneWidget);
    expect(find.text('账号或密码不正确'), findsOneWidget);
    expect(find.textContaining('10002'), findsNothing);
    expect(app.auth.loginCalls, 1);
  });

  testWidgets('FIG.01 登录成功写入会话并进入家庭空间', (tester) async {
    _useTallView(tester);
    final app = _buildApp(
      loginResult: Result.success(_loginResult(familyId: 10)),
      currentResult: Result.success(_current(10, '小院一家')),
    );
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login-account')),
      '13900002222',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'abc12345',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    expect(app.container.read(sessionControllerProvider).state.familyId, 10);
    expect(app.store.savedLogin, isNotNull);
    expect(find.text('小院一家'), findsOneWidget);
  });

  testWidgets('FIG.01 注册入口进入注册页', (tester) async {
    _useTallView(tester);
    final app = _buildApp();
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('login-to-register')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('register-submit')), findsOneWidget);
    expect(app.location, AppRouter.register);
  });

  testWidgets('FIG.02 密码规则与两次不一致由客户端拦截', (tester) async {
    _useTallView(tester);
    final app = _buildApp();
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();
    app.router.go(AppRouter.register);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('register-account')),
      'new@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('register-password')),
      'abc',
    );
    await tester.enterText(
      find.byKey(const Key('register-confirm')),
      'abc',
    );
    await tester.tap(find.byKey(const Key('register-submit')));
    await tester.pumpAndSettle();
    expect(find.text('密码需 8–32 位'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('register-password')),
      'abcd1234',
    );
    await tester.enterText(
      find.byKey(const Key('register-confirm')),
      'abcd12345',
    );
    await tester.tap(find.byKey(const Key('register-submit')));
    await tester.pumpAndSettle();
    expect(find.text('两次输入的密码不一致'), findsOneWidget);
    expect(app.auth.registerCalls, 0);
  });

  testWidgets('FIG.02 重复账号显示 userMessage', (tester) async {
    _useTallView(tester);
    final app = _buildApp(
      registerResult: Result.failure(
        const ApiException(code: ErrorCode.accountExists),
      ),
    );
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();
    app.router.go(AppRouter.register);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('register-account')),
      '13900001111',
    );
    await tester.enterText(
      find.byKey(const Key('register-password')),
      'abcd1234',
    );
    await tester.enterText(
      find.byKey(const Key('register-confirm')),
      'abcd1234',
    );
    await tester.tap(find.byKey(const Key('register-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('register-error')), findsOneWidget);
    expect(find.text('该账号已被注册'), findsOneWidget);
    expect(find.textContaining('10001'), findsNothing);
  });

  testWidgets('FIG.02 注册成功自动登录并去创建/加入家庭', (tester) async {
    _useTallView(tester);
    final app = _buildApp(
      registerResult: Result.success(_loginResult()),
    );
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();
    app.router.go(AppRouter.register);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('register-account')),
      'new@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('register-nickname')),
      '阿May',
    );
    await tester.enterText(
      find.byKey(const Key('register-password')),
      'abcd1234',
    );
    await tester.enterText(
      find.byKey(const Key('register-confirm')),
      'abcd1234',
    );
    await tester.tap(find.byKey(const Key('register-submit')));
    await tester.pumpAndSettle();

    expect(app.auth.registerCalls, 1);
    expect(app.auth.lastNickname, '阿May');
    expect(app.store.savedLogin, isNotNull);
    expect(
      app.container.read(sessionControllerProvider).state.hasToken,
      isTrue,
    );
    expect(
      app.container.read(sessionControllerProvider).state.familyId,
      isNull,
    );
    expect(app.location, AppRouter.familySetup);
    expect(find.byKey(const Key('setup-create-submit')), findsOneWidget);
  });

  testWidgets('FIG.03 创建家庭成功写入 familyId 并进入家庭空间', (tester) async {
    _useTallView(tester);
    final app = _buildApp(
      hasToken: true,
      createResult: Result.success(_family(88, '梧桐里 3 号')),
      currentResult: Result.success(_current(88, '梧桐里 3 号')),
    );
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();
    expect(app.location, AppRouter.familySetup);

    await tester.enterText(
      find.byKey(const Key('setup-family-name')),
      '  梧桐里 3 号  ',
    );
    await tester.tap(find.byKey(const Key('setup-create-submit')));
    await tester.pumpAndSettle();

    expect(app.family.createCalls, 1);
    expect(app.family.lastName, '梧桐里 3 号');
    expect(app.container.read(sessionControllerProvider).state.familyId, 88);
    expect(find.text('梧桐里 3 号'), findsWidgets);
  });

  testWidgets('FIG.03 20001 已有家庭时回填后离开 setup', (tester) async {
    _useTallView(tester);
    final app = _buildApp(
      hasToken: true,
      createResult: Result.failure(
        const ApiException(code: ErrorCode.familyExists),
      ),
      currentResult: Result.success(_current(77, '旧家')),
    );
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('setup-family-name')),
      '新家',
    );
    await tester.tap(find.byKey(const Key('setup-create-submit')));
    await tester.pumpAndSettle();

    expect(app.container.read(sessionControllerProvider).state.familyId, 77);
    expect(find.text('旧家'), findsOneWidget);
  });

  testWidgets('FIG.03 邀请码加入成功写入 familyId', (tester) async {
    _useTallView(tester);
    final app = _buildApp(
      hasToken: true,
      joinResult: Result.success(
        JoinFamilyResult(
          family: _family(66, '朋友家'),
          myRole: 'MEMBER',
          myUserId: 5,
        ),
      ),
      currentResult: Result.success(_current(66, '朋友家')),
    );
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('setup-tab-join')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('setup-invite-code')),
      ' K3M9QX ',
    );
    await tester.tap(find.byKey(const Key('setup-join-submit')));
    await tester.pumpAndSettle();

    expect(app.family.joinCalls, 1);
    expect(app.family.lastInviteCode, 'K3M9QX');
    expect(app.container.read(sessionControllerProvider).state.familyId, 66);
    expect(find.text('朋友家'), findsOneWidget);
  });

  testWidgets('FIG.03 无效邀请码显示 userMessage', (tester) async {
    _useTallView(tester);
    final app = _buildApp(
      hasToken: true,
      joinResult: Result.failure(
        const ApiException(code: ErrorCode.inviteInvalid),
      ),
    );
    addTearDown(app.container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('setup-tab-join')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('setup-invite-code')),
      'BADCODE',
    );
    await tester.tap(find.byKey(const Key('setup-join-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('setup-error')), findsOneWidget);
    expect(find.text('邀请码无效或已过期'), findsOneWidget);
    expect(find.textContaining('20002'), findsNothing);
  });

  testWidgets('F-2 回到登录页清空待上传暂存与队列', (tester) async {
    _useTallView(tester);
    final app = _buildApp();
    addTearDown(app.container.dispose);
    app.container.read(pendingUploadProvider.notifier).set(
          PendingUpload(
            stagedPath: '/tmp/uploads/shot.png',
            fileName: 'shot.png',
            sizeBytes: 2048,
            petId: 101,
            petName: '咪咪',
            shotDate: DateTime(2026, 11, 30),
            description: '',
            clientRequestId: 'req-1',
          ),
        );

    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    expect(app.uploadStore.clearAllCalls, 1);
    expect(app.container.read(pendingUploadProvider), isNull);
    expect(find.byKey(const Key('login-submit')), findsOneWidget);
  });

  testWidgets('F-4 登录页展示会话失效提示且只消费一次', (tester) async {
    _useTallView(tester);
    final app = _buildApp();
    addTearDown(app.container.dispose);
    app.container.read(sessionNoticeProvider.notifier).state =
        '账号已停用，已退出登录';

    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login-session-notice')), findsOneWidget);
    expect(find.text('账号已停用，已退出登录'), findsOneWidget);
    expect(app.container.read(sessionNoticeProvider), isNull);

    await tester.tap(find.byKey(const Key('login-to-register')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('register-submit')), findsOneWidget);

    app.router.go(AppRouter.login);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-session-notice')), findsNothing);
  });

  testWidgets('F-4 家庭 setup 页展示家庭失效提示且只消费一次', (tester) async {
    _useTallView(tester);
    final app = _buildApp(
      hasToken: true,
      currentResult:
          Result.failure(const ApiException(code: ErrorCode.noFamily)),
    );
    addTearDown(app.container.dispose);
    app.container.read(sessionNoticeProvider.notifier).state = '家庭已解散，已退出家庭';

    await tester.pumpWidget(app.widget);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('setup-session-notice')), findsOneWidget);
    expect(find.text('家庭已解散，已退出家庭'), findsOneWidget);
    expect(app.container.read(sessionNoticeProvider), isNull);
  });
}
