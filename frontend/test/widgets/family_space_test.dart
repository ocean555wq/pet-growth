import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_growth_app/app/providers.dart';
import 'package:pet_growth_app/core/result.dart';
import 'package:pet_growth_app/data/local/app_database.dart';
import 'package:pet_growth_app/data/local/secure_store.dart';
import 'package:pet_growth_app/data/models/models.dart';
import 'package:pet_growth_app/data/repositories/auth_repository.dart';
import 'package:pet_growth_app/data/repositories/family_repository.dart';
import 'package:pet_growth_app/data/repositories/pet_repository.dart';
import 'package:pet_growth_app/features/album/album_data.dart';
import 'package:pet_growth_app/features/family/family_data.dart';
import 'package:pet_growth_app/features/family/widgets/dissolve_family_panel.dart';
import 'package:pet_growth_app/features/me/me_pages.dart';
import 'package:pet_growth_app/features/pet/pet_pages.dart';

class _FakeFamilyRepository implements FamilyRepository {
  @override
  Future<Result<FamilyCurrent?>> current() async =>
      Result.success(_currentFamily());

  @override
  Future<Result<InviteCode>> regenerateInviteCode() async =>
      Result.success(
        InviteCode(
          inviteCode: 'K3M9QX',
          expiresAt: DateTime(2026, 12, 8),
          remainingUses: 5,
        ),
      );

  @override
  Future<Result<Family>> create(String name) =>
      throw UnimplementedError();

  @override
  Future<Result<JoinFamilyResult>> join(String inviteCode) =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> removeMember(int userId) =>
      throw UnimplementedError();

  @override
  Future<Result<TransferResult>> transferAdmin(int userId) =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> leave() => throw UnimplementedError();

  String? dissolvedName;

  @override
  Future<Result<bool>> dissolve(String confirmName) async {
    dissolvedName = confirmName;
    return Result.success(true);
  }
}

class _FakePetRepository implements PetRepository {
  @override
  Future<Result<List<Pet>>> list() async => Result.success(_pets());

  @override
  Future<Result<Pet>> create({
    required String name,
    required String type,
    String? breed,
    DateTime? birthDate,
    String? note,
  }) =>
      throw UnimplementedError();

  @override
  Future<Result<Pet>> detail(int petId) => throw UnimplementedError();

  @override
  Future<Result<Pet>> update(int petId, Map<String, dynamic> changes) =>
      throw UnimplementedError();
}

FamilyCurrent _currentFamily() {
  return FamilyCurrent(
    family: Family(
      id: 10,
      name: '小院一家',
      status: 1,
      inviteExpiresAt: DateTime(2026, 12, 8),
      inviteRemainingUses: 5,
      createdAt: DateTime(2026, 11, 1, 9),
    ),
    myRole: 'ADMIN',
    myUserId: 1,
    members: <Member>[
      Member(
        userId: 1,
        account: '13800001111',
        displayName: '小林',
        role: 'ADMIN',
        joinedAt: DateTime(2026, 11, 1, 9),
        isMe: true,
      ),
      Member(
        userId: 2,
        account: '13900002222',
        displayName: '阿May',
        role: 'MEMBER',
        joinedAt: DateTime(2026, 11, 3, 20, 11),
        isMe: false,
      ),
    ],
  );
}

List<Pet> _pets() {
  return <Pet>[
    Pet(
      id: 101,
      name: '咪咪',
      type: '猫',
      breed: '英短',
      birthDate: DateTime(2023, 5, 1),
      sampleCount: 5,
      recognizable: true,
      createdAt: DateTime(2026, 11, 2, 10),
      createdBy: 1,
      createdByName: '小林',
    ),
    Pet(
      id: 102,
      name: '旺财',
      type: '狗',
      breed: '柯基',
      birthDate: DateTime(2022, 10, 10),
      sampleCount: 3,
      recognizable: false,
      createdAt: DateTime(2026, 11, 2, 10, 5),
      createdBy: 1,
      createdByName: '小林',
    ),
  ];
}

Widget _app(Widget home) {
  return ProviderScope(
    overrides: <Override>[
      familyRepositoryProvider.overrideWithValue(_FakeFamilyRepository()),
      petRepositoryProvider.overrideWithValue(_FakePetRepository()),
      appDatabaseProvider.overrideWithValue(AppDatabase()),
    ],
    child: MaterialApp(home: home),
  );
}

void main() {
  testWidgets('FIG.04 家庭空间展示家庭、成员与宠物', (tester) async {
    await tester.pumpWidget(_app(const PetListPage()));
    await tester.pumpAndSettle();

    expect(find.text('小院一家'), findsOneWidget);
    expect(find.text('2 只宠物  ·  2 位成员  ·  私密'), findsOneWidget);
    expect(find.text('小林（我）'), findsOneWidget);
    expect(find.text('阿May'), findsOneWidget);
    expect(find.text('咪咪'), findsOneWidget);
    expect(find.text('旺财'), findsOneWidget);
    expect(find.text('识别样本已达门槛'), findsOneWidget);
    expect(find.text('仅手动归档'), findsOneWidget);
    expect(find.text('生成邀请码'), findsOneWidget);
    expect(find.text('家庭'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);
  });

  testWidgets('FIG.05 打开邀请码弹层自动生成并展示明文', (tester) async {
    await tester.pumpWidget(_app(const PetListPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('生成邀请码'));
    await tester.pumpAndSettle();

    expect(find.text('邀请家人加入'), findsOneWidget);
    expect(find.text('K3M9QX'), findsNWidgets(2));
    expect(find.text('发送邀请'), findsOneWidget);
    expect(find.text('仅管理员可生成邀请码'), findsOneWidget);
  });

  testWidgets('FIG.06 管理员点成员行打开动作表', (tester) async {
    await tester.pumpWidget(_app(const PetListPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('阿May'));
    await tester.pumpAndSettle();

    expect(find.text('转让管理员'), findsOneWidget);
    expect(find.text('移除成员'), findsOneWidget);
    expect(find.text('取消'), findsOneWidget);
  });

  testWidgets('FIG.11 我的页面展示账号、家庭与本机数据', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(const MePage()));
    await tester.pumpAndSettle();

    expect(find.text('我的'), findsNWidgets(2));
    expect(find.text('小林'), findsOneWidget);
    expect(find.text('小院一家'), findsOneWidget);
    expect(find.text('2 位'), findsWidgets);
    expect(find.text('咪咪'), findsOneWidget);
    expect(find.text('识别特征已缓存'), findsOneWidget);
    expect(find.text('清除本机缓存'), findsOneWidget);
    expect(find.text('退出登录'), findsOneWidget);
  });

  testWidgets('FIG.10 解散家庭需输入完整家庭名称', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _FakeFamilyRepository();
    var closed = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          familyRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DissolveFamilyPanel(
                overview: FamilyOverview(
                  current: _currentFamily(),
                  pets: _pets(),
                ),
                onClose: () => closed = true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final confirm = find.widgetWithText(FilledButton, '确认解散');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '小院一');
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '小院一家');
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);

    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(repo.dissolvedName, '小院一家');
    expect(closed, isTrue);
    expect(find.text('家庭已解散'), findsOneWidget);
  });

  testWidgets('F-2 我的页缓存大小包含上传暂存', (tester) async {
    _useTall(tester);
    final database = _FakeAppDatabase(cacheBytes: 1024);
    final fileStore = _FakeUploadFileStore(sizeBytes: 1024);
    await tester.pumpWidget(
      _scoped(const MePage(), database: database, fileStore: fileStore),
    );
    await tester.pumpAndSettle();

    expect(find.text('2.0 KB'), findsOneWidget);
  });

  testWidgets('F-2 清除缓存同时清空暂存并刷新为 0 B', (tester) async {
    _useTall(tester);
    final database = _FakeAppDatabase(cacheBytes: 1024);
    final fileStore = _FakeUploadFileStore(sizeBytes: 3072);
    await tester.pumpWidget(
      _scoped(const MePage(), database: database, fileStore: fileStore),
    );
    await tester.pumpAndSettle();
    expect(find.text('4.0 KB'), findsOneWidget);

    await tester.tap(find.text('清除本机缓存'));
    await tester.pumpAndSettle();

    expect(database.clearCalls, 1);
    expect(fileStore.clearAllCalls, 1);
    expect(find.text('0 B'), findsOneWidget);
    expect(find.text('本机缓存已清除'), findsOneWidget);
  });

  testWidgets('F-2 有未完成上传时清除缓存需确认并放弃队列', (tester) async {
    _useTall(tester);
    final database = _FakeAppDatabase(cacheBytes: 0);
    final fileStore = _FakeUploadFileStore(sizeBytes: 2048);
    final container = ProviderContainer(
      overrides: _overrides(database: database, fileStore: fileStore),
    );
    addTearDown(container.dispose);
    container.read(pendingUploadProvider.notifier).set(
          PendingUpload(
            stagedPath: '/tmp/uploads/shot.png',
            fileName: 'shot.png',
            sizeBytes: 2048,
            petId: 101,
            petName: '咪咪',
            shotDate: DateTime(2026, 11, 30),
            description: '',
            clientRequestId: 'req-1',
            errorMessage: '文件过大或格式不支持',
          ),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MePage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('清除本机缓存'));
    await tester.pumpAndSettle();
    expect(find.text('还有未完成的上传，清除缓存会一并放弃这次上传。'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '清除缓存'));
    await tester.pumpAndSettle();

    expect(fileStore.clearAllCalls, 1);
    expect(container.read(pendingUploadProvider), isNull);
    expect(find.text('0 B'), findsOneWidget);
  });

  testWidgets('F-2 退出登录清空暂存与队列', (tester) async {
    _useTall(tester);
    final database = _FakeAppDatabase(cacheBytes: 0);
    final fileStore = _FakeUploadFileStore(sizeBytes: 0);
    final secureStore = _FakeSecureStore();
    final container = ProviderContainer(
      overrides: <Override>[
        ..._overrides(database: database, fileStore: fileStore),
        secureStoreProvider.overrideWithValue(secureStore),
        authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);
    container.read(pendingUploadProvider.notifier).set(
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
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: MePage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, '退出登录'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '退出登录'));
    await tester.pumpAndSettle();

    expect(fileStore.clearAllCalls, 1);
    expect(database.clearCalls, 1);
    expect(secureStore.clearCalls, 1);
    expect(container.read(pendingUploadProvider), isNull);
  });
}

void _useTall(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

List<Override> _overrides({
  required _FakeAppDatabase database,
  required _FakeUploadFileStore fileStore,
}) =>
    <Override>[
      familyRepositoryProvider.overrideWithValue(_FakeFamilyRepository()),
      petRepositoryProvider.overrideWithValue(_FakePetRepository()),
      appDatabaseProvider.overrideWithValue(database),
      uploadFileStoreProvider.overrideWithValue(fileStore),
    ];

Widget _scoped(
  Widget home, {
  required _FakeAppDatabase database,
  required _FakeUploadFileStore fileStore,
}) =>
    ProviderScope(
      overrides: _overrides(database: database, fileStore: fileStore),
      child: MaterialApp(home: home),
    );

class _FakeAppDatabase extends AppDatabase {
  _FakeAppDatabase({required this.cacheBytes});

  int cacheBytes;
  int clearCalls = 0;

  @override
  Future<int> getCacheSize() async => cacheBytes;

  @override
  Future<void> clearCache() async {
    clearCalls++;
    cacheBytes = 0;
  }
}

class _FakeUploadFileStore implements UploadFileStore {
  _FakeUploadFileStore({required this.sizeBytes});

  int sizeBytes;
  int clearAllCalls = 0;

  @override
  Future<String> stage(PickedImage image) => throw UnimplementedError();

  @override
  Future<void> discard(String path) async {}

  @override
  Future<int> sizeInBytes() async => sizeBytes;

  @override
  Future<void> clearAll() async {
    clearAllCalls++;
    sizeBytes = 0;
  }
}

class _FakeSecureStore extends SecureStore {
  int clearCalls = 0;

  @override
  Future<String?> readRefreshToken() async => 'refresh-token';

  @override
  Future<void> clear() async {
    clearCalls++;
  }
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<Result<bool>> logout(String refreshToken) async =>
      Result.success(true);

  @override
  Future<Result<LoginResult>> login({
    required String account,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<Result<LoginResult>> register({
    required String account,
    required String password,
    String? nickname,
  }) =>
      throw UnimplementedError();
}
