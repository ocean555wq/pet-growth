import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pet_growth_app/app/providers.dart';
import 'package:pet_growth_app/core/api_exception.dart';
import 'package:pet_growth_app/core/error_code.dart';
import 'package:pet_growth_app/core/result.dart';
import 'package:pet_growth_app/data/models/models.dart';
import 'package:pet_growth_app/data/repositories/family_repository.dart';
import 'package:pet_growth_app/data/repositories/pet_repository.dart';
import 'package:pet_growth_app/data/repositories/photo_repository.dart';
import 'package:pet_growth_app/features/pet/pet_pages.dart';

class _FakeFamilyRepository implements FamilyRepository {
  _FakeFamilyRepository({this.role = 'ADMIN'});

  final String role;

  @override
  Future<Result<FamilyCurrent?>> current() async => Result.success(
        FamilyCurrent(
          family: Family(
            id: 10,
            name: '小院一家',
            status: 1,
            inviteExpiresAt: DateTime(2026, 12, 8),
            inviteRemainingUses: 5,
            createdAt: DateTime(2026, 11, 1, 9),
          ),
          myRole: role,
          myUserId: role == 'ADMIN' ? 1 : 2,
          members: <Member>[
            Member(
              userId: 1,
              account: '13800001111',
              displayName: '小林',
              role: 'ADMIN',
              joinedAt: DateTime(2026, 11, 1, 9),
              isMe: role == 'ADMIN',
            ),
            Member(
              userId: 2,
              account: '13900002222',
              displayName: '阿May',
              role: 'MEMBER',
              joinedAt: DateTime(2026, 11, 3, 20, 11),
              isMe: role != 'ADMIN',
            ),
          ],
        ),
      );

  @override
  Future<Result<InviteCode>> regenerateInviteCode() =>
      throw UnimplementedError();

  @override
  Future<Result<Family>> create(String name) => throw UnimplementedError();

  @override
  Future<Result<JoinFamilyResult>> join(String inviteCode) =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> removeMember(int userId) => throw UnimplementedError();

  @override
  Future<Result<TransferResult>> transferAdmin(int userId) =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> leave() => throw UnimplementedError();

  @override
  Future<Result<bool>> dissolve(String confirmName) =>
      throw UnimplementedError();
}

class _FakePetRepository implements PetRepository {
  final Map<int, Pet> pets = <int, Pet>{
    101: Pet(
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
    102: Pet(
      id: 102,
      name: '旺财',
      type: '狗',
      breed: '柯基',
      sampleCount: 3,
      recognizable: false,
      createdAt: DateTime(2026, 11, 2, 10, 5),
      createdBy: 1,
      createdByName: '小林',
    ),
  };

  int createCalls = 0;
  Map<String, Object?>? lastCreate;
  int updateCalls = 0;
  int? updatedPetId;
  Map<String, dynamic>? lastChanges;

  @override
  Future<Result<List<Pet>>> list() async => Result.success(pets.values.toList());

  @override
  Future<Result<Pet>> create({
    required String name,
    required String type,
    String? breed,
    DateTime? birthDate,
    String? note,
  }) async {
    createCalls++;
    lastCreate = <String, Object?>{
      'name': name,
      'type': type,
      'breed': breed,
      'birthDate': birthDate,
      'note': note,
    };
    final pet = Pet(
      id: 301,
      name: name,
      type: type,
      breed: breed,
      birthDate: birthDate,
      note: note,
      sampleCount: 0,
      recognizable: false,
      createdAt: DateTime(2026, 12, 1, 9),
      createdBy: 1,
      createdByName: '小林',
    );
    pets[pet.id] = pet;
    return Result.success(pet);
  }

  @override
  Future<Result<Pet>> detail(int petId) async {
    final pet = pets[petId];
    if (pet == null) {
      return Result.failure(const ApiException(code: ErrorCode.petNotFound));
    }
    return Result.success(pet);
  }

  @override
  Future<Result<Pet>> update(int petId, Map<String, dynamic> changes) async {
    updateCalls++;
    updatedPetId = petId;
    lastChanges = changes;
    final base = pets[petId]!;
    final updated = base.copyWith(
      name: changes['name'] as String? ?? base.name,
      type: changes['type'] as String? ?? base.type,
      breed: changes.containsKey('breed')
          ? changes['breed'] as String?
          : base.breed,
      note:
          changes.containsKey('note') ? changes['note'] as String? : base.note,
    );
    pets[petId] = updated;
    return Result.success(updated);
  }
}

class _FakePhotoRepository implements PhotoRepository {
  int? timelinePetId;
  int? timelineSize;

  @override
  Future<Result<PhotoPage>> timeline(
    int petId, {
    int page = 1,
    int size = 20,
    String sort = 'shotDate,desc',
  }) async {
    timelinePetId = petId;
    timelineSize = size;
    return Result.success(
      PhotoPage(list: _photos(petId), total: 8, page: page, size: size),
    );
  }

  @override
  Future<Result<Photo>> upload({
    required String filePath,
    required int petId,
    required DateTime shotDate,
    required String clientRequestId,
    String? description,
  }) =>
      throw UnimplementedError();

  @override
  Future<Result<Photo>> detail(int photoId) => throw UnimplementedError();

  @override
  Future<Result<Photo>> update(int photoId, Map<String, dynamic> changes) =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> delete(int photoId) => throw UnimplementedError();
}

List<Photo> _photos(int petId) {
  Photo make(int id, DateTime shotDate) => Photo(
        id: id,
        petId: petId,
        url: 'assets/mock/photo_${petId % 3 + 1}.png',
        thumbUrl: 'assets/mock/photo_${petId % 3 + 1}.png',
        shotDate: shotDate,
        mimeType: 'image/jpeg',
        sizeBytes: 1024,
        isSample: false,
        createdBy: 1,
        createdByName: '小林',
        createdByActive: true,
        createdAt: DateTime(2026, 11, 20, 10, 30),
      );
  return <Photo>[
    make(9001, DateTime(2026, 11, 20)),
    make(9002, DateTime(2026, 11, 18)),
  ];
}

Widget _stub(String label) => Scaffold(body: Center(child: Text(label)));

GoRouter _router(String initialLocation) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(
        path: '/pets',
        builder: (context, state) => _stub('PET_LIST'),
      ),
      GoRoute(
        path: '/pets/new',
        builder: (context, state) => const PetCreatePage(),
      ),
      GoRoute(
        path: '/pets/switch',
        builder: (context, state) => const PetSwitchPage(),
      ),
      GoRoute(
        path: '/pets/:petId',
        builder: (context, state) => const PetDetailPage(),
      ),
      GoRoute(
        path: '/pets/:petId/edit',
        builder: (context, state) => const PetEditPage(),
      ),
      GoRoute(
        path: '/pets/:petId/readonly',
        builder: (context, state) => const PetReadonlyPage(),
      ),
      GoRoute(
        path: '/pets/:petId/samples',
        builder: (context, state) => _stub('SAMPLES'),
      ),
      GoRoute(
        path: '/pets/:petId/photos',
        builder: (context, state) => _stub('PHOTOS'),
      ),
      GoRoute(
        path: '/pets/:petId/diaries',
        builder: (context, state) => _stub('DIARIES'),
      ),
      GoRoute(
        path: '/photos/:photoId',
        builder: (context, state) => _stub('PHOTO_DETAIL'),
      ),
    ],
  );
}

Widget _app({
  required GoRouter router,
  required _FakePetRepository pets,
  String role = 'ADMIN',
}) {
  return ProviderScope(
    overrides: <Override>[
      familyRepositoryProvider
          .overrideWithValue(_FakeFamilyRepository(role: role)),
      petRepositoryProvider.overrideWithValue(pets),
      photoRepositoryProvider.overrideWithValue(_FakePhotoRepository()),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('FIG.12 管理员档案页展示详情并提供编辑入口', (tester) async {
    _useTallView(tester);
    final pets = _FakePetRepository();
    await tester.pumpWidget(
      _app(router: _router('/pets/101'), pets: pets),
    );
    await tester.pumpAndSettle();

    expect(find.text('咪咪'), findsWidgets);
    expect(find.text('PET-101'), findsOneWidget);
    expect(find.text('识别样本已达门槛'), findsOneWidget);
    expect(find.text('相册'), findsOneWidget);
    expect(find.text('日记'), findsOneWidget);
    expect(find.text('识别样本'), findsOneWidget);
    expect(find.text('类型'), findsOneWidget);
    expect(find.text('出生'), findsOneWidget);
    expect(find.text('品种'), findsOneWidget);
    expect(find.text('备注'), findsOneWidget);
    expect(find.textContaining('2023.05.01'), findsOneWidget);
    expect(find.text('最近的照片'), findsOneWidget);
    expect(find.text('还没有照片，去相册记录第一张吧。'), findsNothing);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsOneWidget);

    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(find.text('编辑档案'), findsOneWidget);
  });

  testWidgets('FIG.12 日记分段跳转到该宠物日记列表', (tester) async {
    _useTallView(tester);
    final pets = _FakePetRepository();
    await tester.pumpWidget(
      _app(router: _router('/pets/101'), pets: pets),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('segment-diary')));
    await tester.pumpAndSettle();
    expect(find.text('DIARIES'), findsOneWidget);
  });

  testWidgets('FIG.12 普通成员点编辑进入只读页', (tester) async {
    _useTallView(tester);
    final pets = _FakePetRepository();
    await tester.pumpWidget(
      _app(router: _router('/pets/101'), pets: pets, role: 'MEMBER'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();

    expect(find.text('只读'), findsOneWidget);
    expect(find.text('普通成员'), findsOneWidget);
    expect(find.text('编辑档案'), findsOneWidget);
    expect(find.text('编辑'), findsNothing);
  });

  testWidgets('FIG.13 空名称阻断提交且不调用创建接口', (tester) async {
    _useTallView(tester);
    final pets = _FakePetRepository();
    await tester.pumpWidget(
      _app(router: _router('/pets/new'), pets: pets),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('pet-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('请填写宠物名称'), findsOneWidget);
    expect(pets.createCalls, 0);
  });

  testWidgets('FIG.13 创建成功后回列表并切换当前宠物', (tester) async {
    _useTallView(tester);
    final pets = _FakePetRepository();
    await tester.pumpWidget(
      _app(router: _router('/pets/new'), pets: pets, role: 'MEMBER'),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('pet-name-field')), '橘子');
    await tester.tap(find.byKey(const Key('pet-type-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('狗').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pet-breed-field')), '柴犬');
    await tester.enterText(
      find.byKey(const Key('pet-note-field')),
      '爱拆家的小朋友',
    );
    await tester.tap(find.byKey(const Key('pet-save-button')));
    await tester.pumpAndSettle();

    expect(pets.createCalls, 1);
    expect(pets.lastCreate?['name'], '橘子');
    expect(pets.lastCreate?['type'], '狗');
    expect(pets.lastCreate?['breed'], '柴犬');
    expect(pets.lastCreate?['note'], '爱拆家的小朋友');
    expect(pets.lastCreate?['birthDate'], isNull);
    expect(find.text('PET_LIST'), findsOneWidget);
    expect(find.text('档案已创建'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.text('PET_LIST')),
    );
    expect(container.read(currentPetIdProvider), 301);
  });

  testWidgets('FIG.14 预填档案且保存只提交变更字段', (tester) async {
    _useTallView(tester);
    final pets = _FakePetRepository();
    await tester.pumpWidget(
      _app(router: _router('/pets/101'), pets: pets),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();

    expect(find.text('咪咪'), findsOneWidget);
    expect(find.text('猫'), findsOneWidget);
    expect(find.text('英短'), findsOneWidget);
    expect(find.text('PET-101'), findsOneWidget);
    expect(find.text('第一版不提供'), findsOneWidget);
    final changeButton =
        tester.widget<TextButton>(find.widgetWithText(TextButton, '更换'));
    expect(changeButton.onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('pet-note-field')),
      '右后脚有一点白',
    );
    await tester.tap(find.byKey(const Key('pet-save-button')));
    await tester.pumpAndSettle();

    expect(pets.updateCalls, 1);
    expect(pets.updatedPetId, 101);
    expect(pets.lastChanges, <String, dynamic>{'note': '右后脚有一点白'});
    expect(find.text('档案已保存'), findsOneWidget);
    expect(find.byIcon(Icons.swap_horiz_rounded), findsOneWidget);
  });

  testWidgets('FIG.14 普通成员直接进入编辑路由被重定向到只读', (tester) async {
    _useTallView(tester);
    final pets = _FakePetRepository();
    await tester.pumpWidget(
      _app(router: _router('/pets/101/edit'), pets: pets, role: 'MEMBER'),
    );
    await tester.pumpAndSettle();

    expect(find.text('只读'), findsOneWidget);
    expect(find.text('普通成员'), findsOneWidget);
    expect(find.text('编辑'), findsNothing);
  });

  testWidgets('FIG.15 只读页展示能力说明与相册入口', (tester) async {
    _useTallView(tester);
    final pets = _FakePetRepository();
    await tester.pumpWidget(
      _app(router: _router('/pets/101/readonly'), pets: pets, role: 'MEMBER'),
    );
    await tester.pumpAndSettle();

    expect(find.text('只读'), findsOneWidget);
    expect(find.text('普通成员'), findsOneWidget);
    expect(find.text('编辑档案'), findsOneWidget);
    expect(find.text('仅管理员'), findsOneWidget);
    expect(find.text('识别样本'), findsOneWidget);
    expect(find.text('可登记'), findsOneWidget);
    expect(find.text('加照片 / 日记'), findsOneWidget);
    expect(find.text('可以'), findsOneWidget);
    expect(find.text('相册'), findsOneWidget);
    expect(find.text('写日记'), findsOneWidget);

    await tester.tap(find.text('识别样本'));
    await tester.pumpAndSettle();
    expect(find.text('SAMPLES'), findsOneWidget);
  });

  testWidgets('FIG.16 切换页标记当前项并回写当前宠物', (tester) async {
    _useTallView(tester);
    final pets = _FakePetRepository();
    await tester.pumpWidget(
      _app(router: _router('/pets/101'), pets: pets),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
    await tester.pumpAndSettle();

    expect(find.text('切到哪只？'), findsOneWidget);
    expect(find.text('家庭 2 只'), findsOneWidget);
    expect(find.text('切换只改变当前浏览的宠物，不改变任何照片的归属。'), findsOneWidget);
    expect(find.text('当前'), findsOneWidget);
    expect(find.text('仅手动归档'), findsOneWidget);
    expect(find.text('样本 5'), findsOneWidget);
    expect(find.text('样本 3'), findsOneWidget);
    expect(find.text('端侧识别'), findsOneWidget);
    expect(find.text('已启用 · 1 只'), findsOneWidget);
    expect(find.text('第一版仅用已登记宠物作为候选；其他宠物仍可手动归档。'), findsOneWidget);

    await tester.tap(find.text('旺财').first);
    await tester.pumpAndSettle();

    expect(find.text('咪咪'), findsWidgets);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(PetDetailPage)),
    );
    expect(container.read(currentPetIdProvider), 102);
  });
}
