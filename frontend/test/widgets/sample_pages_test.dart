import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pet_growth_app/app/providers.dart';
import 'package:pet_growth_app/core/api_exception.dart';
import 'package:pet_growth_app/core/error_code.dart';
import 'package:pet_growth_app/core/result.dart';
import 'package:pet_growth_app/data/local/secure_store.dart';
import 'package:pet_growth_app/data/models/models.dart';
import 'package:pet_growth_app/data/repositories/config_repository.dart';
import 'package:pet_growth_app/data/repositories/family_repository.dart';
import 'package:pet_growth_app/data/repositories/pet_repository.dart';
import 'package:pet_growth_app/data/repositories/photo_repository.dart';
import 'package:pet_growth_app/data/repositories/sample_repository.dart';
import 'package:pet_growth_app/features/pet/pet_pages.dart';
import 'package:pet_growth_app/features/recognize/recognize_pages.dart';
import 'package:pet_growth_app/features/recognize/sample_data.dart';

class _FakeFamilyRepository implements FamilyRepository {
  _FakeFamilyRepository({required this.role});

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
  _FakePetRepository();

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
      birthDate: DateTime(2022, 10, 10),
      sampleCount: 3,
      recognizable: false,
      createdAt: DateTime(2026, 11, 2, 10, 5),
      createdBy: 1,
      createdByName: '小林',
    ),
  };

  @override
  Future<Result<List<Pet>>> list() async => Result.success(pets.values.toList());

  @override
  Future<Result<Pet>> detail(int petId) async {
    final pet = pets[petId];
    if (pet == null) {
      return Result.failure(const ApiException(code: ErrorCode.petNotFound));
    }
    return Result.success(pet);
  }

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
  Future<Result<Pet>> update(int petId, Map<String, dynamic> changes) =>
      throw UnimplementedError();
}

class _FakePhotoRepository implements PhotoRepository {
  _FakePhotoRepository(this.sampledPhotoIds, {this.photoIdsByPet = const {}});

  final Set<int> sampledPhotoIds;
  final Map<int, List<int>> photoIdsByPet;

  @override
  Future<Result<PhotoPage>> timeline(
    int petId, {
    int page = 1,
    int size = 20,
    String sort = 'shotDate,desc',
  }) async {
    final all = _photoIds(petId)
        .map((id) => _photo(id, petId, sampledPhotoIds.contains(id)))
        .toList();
    final start = (page - 1) * size;
    final photos = start >= all.length
        ? <Photo>[]
        : all.sublist(start, math.min(start + size, all.length));
    return Result.success(
      PhotoPage(list: photos, total: all.length, page: page, size: size),
    );
  }

  List<int> _photoIds(int petId) {
    final custom = photoIdsByPet[petId];
    if (custom != null) return custom;
    if (petId == 101) return <int>[9001, 9002, 9003, 9004, 9005, 9006, 9007];
    return <int>[9046, 9047, 9048];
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

class _FakeSampleRepository implements SampleRepository {
  _FakeSampleRepository({required this.samples, required this.sampledPhotoIds});

  final List<PetSample> samples;
  final Set<int> sampledPhotoIds;
  int addCalls = 0;
  int? lastAddPetId;
  int? lastAddPhotoId;
  int removeCalls = 0;
  int? lastRemovedId;
  bool failRemoveForbidden = false;
  bool failAddDuplicate = false;

  @override
  Future<Result<SamplePage>> list(
    int petId, {
    int page = 1,
    int size = 20,
  }) async {
    final items = samples.where((sample) => sample.petId == petId).toList();
    return Result.success(
      SamplePage(
        list: items,
        total: items.length,
        page: page,
        size: size,
        sampleMinCount: 5,
        modelVersion: 'pet-emb-v1-int8',
      ),
    );
  }

  @override
  Future<Result<PetSample>> add(int petId, int photoId) async {
    addCalls++;
    lastAddPetId = petId;
    lastAddPhotoId = photoId;
    if (failAddDuplicate) {
      return Result.failure(const ApiException(code: ErrorCode.sampleExists));
    }
    final sample = PetSample(
      id: 600 + samples.length,
      petId: petId,
      photoId: photoId,
      url: 'assets/mock/photo_${photoId % 3 + 1}.png',
      thumbUrl: 'assets/mock/photo_${photoId % 3 + 1}.png',
      createdAt: DateTime(2026, 12, 1, 9),
      createdBy: 2,
      createdByName: '阿May',
    );
    samples.add(sample);
    sampledPhotoIds.add(photoId);
    return Result.success(sample);
  }

  @override
  Future<Result<bool>> remove(int sampleId) async {
    removeCalls++;
    lastRemovedId = sampleId;
    if (failRemoveForbidden) {
      return Result.failure(const ApiException(code: ErrorCode.forbidden));
    }
    final target = samples.where((sample) => sample.id == sampleId).toList();
    for (final sample in target) {
      samples.remove(sample);
      sampledPhotoIds.remove(sample.photoId);
    }
    return Result.success(true);
  }
}

class _FakeConfigRepository implements ConfigRepository {
  @override
  Future<Result<RecognizeConfig>> recognize() async =>
      Result.success(const RecognizeConfig(
        modelVersion: 'pet-emb-v1-int8',
        sampleMinCount: 5,
        threshold: 0.78,
        diffThreshold: 0.05,
        candidateLimit: 2,
      ));
}

Photo _photo(int id, int petId, bool isSample) => Photo(
      id: id,
      petId: petId,
      url: 'assets/mock/photo_${id % 3 + 1}.png',
      thumbUrl: 'assets/mock/photo_${id % 3 + 1}.png',
      shotDate: DateTime(2026, 11, 20),
      mimeType: 'image/jpeg',
      sizeBytes: 1200000,
      isSample: isSample,
      createdBy: 1,
      createdByName: '小林',
      createdByActive: true,
      createdAt: DateTime(2026, 11, 20, 18, 30),
    );

PetSample _sample(int id, int petId, int photoId, int createdBy) => PetSample(
      id: id,
      petId: petId,
      photoId: photoId,
      url: 'assets/mock/photo_${photoId % 3 + 1}.png',
      thumbUrl: 'assets/mock/photo_${photoId % 3 + 1}.png',
      createdAt: DateTime(2026, 11, 10 + id % 5, 18, 30),
      createdBy: createdBy,
      createdByName: createdBy == 1 ? '小林' : '阿May',
    );

Widget _stub(String label) => Scaffold(body: Center(child: Text(label)));

class _Harness {
  _Harness({this.role = 'ADMIN'})
      : sampledPhotoIds = <int>{9001, 9002, 9003, 9004, 9005, 9046, 9047, 9048},
        samples = <PetSample>[
          _sample(501, 101, 9001, 1),
          _sample(502, 101, 9002, 1),
          _sample(503, 101, 9003, 1),
          _sample(504, 101, 9004, 1),
          _sample(505, 101, 9005, 2),
          _sample(506, 102, 9046, 1),
          _sample(507, 102, 9047, 1),
          _sample(508, 102, 9048, 1),
        ] {
    pets = _FakePetRepository();
    samplesRepo = _FakeSampleRepository(
      samples: samples,
      sampledPhotoIds: sampledPhotoIds,
    );
    photos = _FakePhotoRepository(sampledPhotoIds);
  }

  final String role;
  final Set<int> sampledPhotoIds;
  final List<PetSample> samples;
  late final _FakePetRepository pets;
  late final _FakeSampleRepository samplesRepo;
  late final _FakePhotoRepository photos;

  Widget app(String initialLocation) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: <RouteBase>[
        GoRoute(
          path: '/pets',
          builder: (context, state) => _stub('PET_LIST'),
        ),
        GoRoute(
          path: '/pets/:petId',
          builder: (context, state) => const PetDetailPage(),
        ),
        GoRoute(
          path: '/pets/:petId/samples',
          builder: (context, state) => const SampleListPage(),
        ),
        GoRoute(
          path: '/pets/:petId/samples/insufficient',
          builder: (context, state) => const SampleInsufficientPage(),
        ),
        GoRoute(
          path: '/pets/:petId/photos',
          builder: (context, state) => _stub('ALBUM'),
        ),
        GoRoute(
          path: '/photos/:photoId',
          builder: (context, state) => _stub('PHOTO_DETAIL'),
        ),
      ],
    );
    return ProviderScope(
      overrides: <Override>[
        initialSessionProvider.overrideWithValue(
          SessionSnapshot(
            hasToken: true,
            userId: role == 'ADMIN' ? 1 : 2,
            familyId: 10,
          ),
        ),
        familyRepositoryProvider
            .overrideWithValue(_FakeFamilyRepository(role: role)),
        petRepositoryProvider.overrideWithValue(pets),
        photoRepositoryProvider.overrideWithValue(photos),
        sampleRepositoryProvider.overrideWithValue(samplesRepo),
        configRepositoryProvider.overrideWithValue(_FakeConfigRepository()),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }
}

void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('FIG.17 管理员看到全部样本的移除入口', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101/samples'));
    await tester.pumpAndSettle();

    expect(find.text('已登记 5 / 5'), findsOneWidget);
    expect(find.text('≥ 5 张可用'), findsOneWidget);
    expect(find.text('S-01'), findsOneWidget);
    expect(find.text('S-05'), findsOneWidget);
    expect(find.text('只使用人工确认过的照片做样本；识别结果不会自动加入。'),
        findsOneWidget);
    for (final id in <int>[501, 502, 503, 504, 505]) {
      expect(find.byKey(Key('sample-remove-$id')), findsOneWidget);
    }
  });

  testWidgets('FIG.17 成员只看到自己创建的样本移除入口', (tester) async {
    _useTallView(tester);
    final harness = _Harness(role: 'MEMBER');
    await tester.pumpWidget(harness.app('/pets/101/samples'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sample-remove-505')), findsOneWidget);
    for (final id in <int>[501, 502, 503, 504]) {
      expect(find.byKey(Key('sample-remove-$id')), findsNothing);
    }
  });

  testWidgets('FIG.17 从弹层选择照片后登记并刷新列表', (tester) async {
    _useTallView(tester);
    final harness = _Harness(role: 'MEMBER');
    await tester.pumpWidget(harness.app('/pets/101/samples'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('sample-add-tile')));
    await tester.pumpAndSettle();
    expect(find.text('点击照片即可登记为参考样本。'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sample-picker-9006')));
    await tester.pumpAndSettle();

    expect(harness.samplesRepo.addCalls, 1);
    expect(harness.samplesRepo.lastAddPetId, 101);
    expect(harness.samplesRepo.lastAddPhotoId, 9006);
    expect(find.text('点击照片即可登记为参考样本。'), findsNothing);
    expect(find.text('从该宠物已确认的照片中挑选'), findsOneWidget);
    expect(find.text('已登记 6 / 5'), findsOneWidget);
    expect(find.text('S-06'), findsOneWidget);
    expect(find.text('已登记为参考样本'), findsOneWidget);
  });

  testWidgets('FIG.18 未达标页展示差额、暂停提示与无可用照片空态', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(
      harness.app('/pets/102/samples/insufficient'),
    );
    await tester.pumpAndSettle();

    expect(find.text('已登记 3 / 5'), findsOneWidget);
    expect(find.text('还差 2 张达到最低门槛'), findsOneWidget);
    expect(find.text('未达门槛'), findsOneWidget);
    expect(find.text('样本不足，识别暂停。'), findsOneWidget);
    expect(find.text('可选的相册照片'), findsOneWidget);
    expect(find.byKey(const Key('sample-no-available')), findsOneWidget);
    expect(find.text('暂无可选照片（相册中的照片都已登记）'), findsOneWidget);
    expect(
      find.text('照片占画面较小或有多只宠物同框时，不适合作为参考样本。'),
      findsOneWidget,
    );
    expect(find.text('参与识别'), findsNothing);
  });

  testWidgets('样本达到门槛后可生成本机特征，生成前显示待生成', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101/samples'));
    await tester.pumpAndSettle();

    final regenerate = tester.widget<FilledButton>(
      find.byKey(const Key('regenerate-button')),
    );
    expect(regenerate.onPressed, isNotNull);

    expect(find.text('MobileNetV3 Small'), findsOneWidget);
    expect(find.text('待生成'), findsOneWidget);
  });

  testWidgets('FIG.12 识别样本分段跳转到样本页', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('segment-samples')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sample-add-tile')), findsOneWidget);
    expect(find.text('已登记 5 / 5'), findsOneWidget);
  });

  test('F-3 样本候选按页加载、过滤已登记样本且不重复', () async {
    final ids = <int>[
      9001,
      9002,
      9003,
      9004,
      9005,
      for (var i = 0; i < 35; i++) 9100 + i,
    ];
    final fake = _FakePhotoRepository(
      <int>{9001, 9002, 9003, 9004, 9005},
      photoIdsByPet: <int, List<int>>{101: ids},
    );
    final container = ProviderContainer(
      overrides: <Override>[
        photoRepositoryProvider.overrideWithValue(fake),
      ],
    );
    addTearDown(container.dispose);

    var state = await container.read(availablePhotosProvider(101).future);
    expect(state.scanned, 30);
    expect(state.photos.length, 25);
    expect(state.hasMore, isTrue);

    await container.read(availablePhotosProvider(101).notifier).loadMore();
    state = container.read(availablePhotosProvider(101)).requireValue;
    expect(state.scanned, 40);
    expect(state.photos.length, 35);
    expect(state.hasMore, isFalse);
    expect(state.photos.map((photo) => photo.id).toSet().length, 35);
    expect(state.photos.where((photo) => photo.isSample), isEmpty);
  });
}
