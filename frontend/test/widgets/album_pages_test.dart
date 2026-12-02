import 'dart:convert';
import 'dart:io';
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
import 'package:pet_growth_app/data/repositories/family_repository.dart';
import 'package:pet_growth_app/data/repositories/pet_repository.dart';
import 'package:pet_growth_app/data/repositories/photo_repository.dart';
import 'package:pet_growth_app/data/repositories/sample_repository.dart';
import 'package:pet_growth_app/features/album/album_data.dart';
import 'package:pet_growth_app/features/album/album_pages.dart';

const String _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
    'z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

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
  final Map<int, Pet> pets = <int, Pet>{
    101: Pet(
      id: 101,
      name: '咪咪',
      type: '猫',
      breed: '英短',
      birthDate: DateTime(2023, 5, 1),
      sampleCount: 3,
      recognizable: false,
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
      sampleCount: 0,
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
  _FakePhotoRepository() {
    for (final photo in <Photo>[
      _seed(9001, DateTime(2026, 11, 30), createdBy: 1, isSample: true),
      _seed(9002, DateTime(2026, 11, 29), createdBy: 1, isSample: true),
      _seed(9003, DateTime(2026, 11, 25), createdBy: 1, isSample: true),
      _seed(9010, DateTime(2026, 11, 28), createdBy: 1),
      _seed(9004, DateTime(2026, 10, 18), createdBy: 2),
      _seed(9005, DateTime(2026, 9, 1), createdBy: 2),
    ]) {
      photos[photo.id] = photo;
    }
  }

  final Map<int, Photo> photos = <int, Photo>{};
  int uploadCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  int failUploads = 0;
  int failNextTimelinePageOnce = 0;
  int timelineCalls = 0;
  String? lastClientRequestId;
  String? lastDescription;
  Map<String, dynamic>? lastChanges;

  void seedMany(int count) {
    for (var i = 1; i <= count; i++) {
      final photo = _seed(
        8000 + i,
        DateTime(2026, 8, 1).subtract(Duration(days: i)),
        createdBy: 1,
      );
      photos[photo.id] = photo;
    }
  }

  Photo _seed(
    int id,
    DateTime shotDate, {
    required int createdBy,
    bool isSample = false,
  }) =>
      Photo(
        id: id,
        petId: 101,
        petName: '咪咪',
        url: 'assets/mock/photo_${id % 3 + 1}.png',
        thumbUrl: 'assets/mock/photo_${id % 3 + 1}.png',
        shotDate: shotDate,
        description: id == 9010 ? '旧描述' : null,
        mimeType: 'image/jpeg',
        sizeBytes: 1200000,
        width: 2048,
        height: 1536,
        isSample: isSample,
        createdBy: createdBy,
        createdByName: createdBy == 1 ? '小林' : '阿May',
        createdByActive: true,
        createdAt: DateTime(2026, 11, 20, 18, 30),
      );

  @override
  Future<Result<PhotoPage>> timeline(
    int petId, {
    int page = 1,
    int size = 20,
    String sort = 'shotDate,desc',
  }) async {
    timelineCalls++;
    if (page > 1 && failNextTimelinePageOnce > 0) {
      failNextTimelinePageOnce--;
      return Result.failure(const ApiException(code: ErrorCode.serverError));
    }
    final all = photos.values
        .where((photo) => photo.petId == petId)
        .toList()
      ..sort((a, b) => b.shotDate.compareTo(a.shotDate));
    final start = (page - 1) * size;
    final list = start >= all.length
        ? <Photo>[]
        : all.sublist(start, math.min(start + size, all.length));
    return Result.success(
      PhotoPage(list: list, total: all.length, page: page, size: size),
    );
  }

  @override
  Future<Result<Photo>> upload({
    required String filePath,
    required int petId,
    required DateTime shotDate,
    required String clientRequestId,
    String? description,
  }) async {
    uploadCalls++;
    lastClientRequestId = clientRequestId;
    lastDescription = description;
    if (failUploads > 0) {
      failUploads--;
      return Result.failure(const ApiException(code: ErrorCode.uploadRejected));
    }
    final photo = _seed(9049, shotDate, createdBy: 1).copyWith(
      petId: petId,
      description: description,
      isSample: false,
    );
    photos[photo.id] = photo;
    return Result.success(photo);
  }

  @override
  Future<Result<Photo>> detail(int photoId) async {
    final photo = photos[photoId];
    if (photo == null) {
      return Result.failure(const ApiException(code: ErrorCode.photoNotFound));
    }
    return Result.success(photo);
  }

  @override
  Future<Result<Photo>> update(int photoId, Map<String, dynamic> changes) async {
    updateCalls++;
    lastChanges = changes;
    final photo = photos[photoId];
    if (photo == null) {
      return Result.failure(const ApiException(code: ErrorCode.photoNotFound));
    }
    var updated = photo;
    if (changes.containsKey('shotDate')) {
      updated = updated.copyWith(
        shotDate: DateTime.parse(changes['shotDate'] as String),
      );
    }
    if (changes.containsKey('description')) {
      final value = (changes['description'] as String).trim();
      updated = updated.copyWith(description: value.isEmpty ? null : value);
    }
    if (changes.containsKey('petId')) {
      updated = updated.copyWith(petId: changes['petId'] as int);
    }
    photos[photoId] = updated;
    return Result.success(updated);
  }

  @override
  Future<Result<bool>> delete(int photoId) async {
    deleteCalls++;
    final photo = photos[photoId];
    if (photo == null) {
      return Result.failure(const ApiException(code: ErrorCode.photoNotFound));
    }
    if (photo.isSample) {
      return Result.failure(
        const ApiException(code: ErrorCode.photoLinkedSample),
      );
    }
    photos.remove(photoId);
    return Result.success(true);
  }
}

class _FakeSampleRepository implements SampleRepository {
  _FakeSampleRepository(this.samples);

  final List<PetSample> samples;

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
  Future<Result<PetSample>> add(int petId, int photoId) =>
      throw UnimplementedError();

  @override
  Future<Result<bool>> remove(int sampleId) => throw UnimplementedError();
}

PetSample _sample(int id, int petId, int photoId) => PetSample(
      id: id,
      petId: petId,
      photoId: photoId,
      url: 'assets/mock/photo_${photoId % 3 + 1}.png',
      thumbUrl: 'assets/mock/photo_${photoId % 3 + 1}.png',
      createdAt: DateTime(2026, 11, 20, 18, 30),
      createdBy: 1,
      createdByName: '小林',
    );

class _FakePicker implements GalleryPicker {
  _FakePicker(this.file);

  final PickedImage? file;
  int calls = 0;

  @override
  Future<PickedImage?> pick() async {
    calls++;
    return file;
  }
}

class _FakeFileStore implements UploadFileStore {
  final List<String> discarded = <String>[];
  int clearAllCalls = 0;
  int sizeBytes = 0;

  @override
  Future<String> stage(PickedImage image) async => image.path;

  @override
  Future<void> discard(String path) async {
    discarded.add(path);
  }

  @override
  Future<int> sizeInBytes() async => sizeBytes;

  @override
  Future<void> clearAll() async {
    clearAllCalls++;
    sizeBytes = 0;
    discarded.clear();
  }
}

Widget _stub(String label) => Scaffold(body: Center(child: Text(label)));

class _Harness {
  _Harness({this.role = 'ADMIN', PickedImage? picked})
      : photos = _FakePhotoRepository(),
        samples = _FakeSampleRepository(<PetSample>[
          _sample(501, 101, 9001),
          _sample(502, 101, 9002),
          _sample(503, 101, 9003),
        ]),
        picker = _FakePicker(picked),
        fileStore = _FakeFileStore();

  final String role;
  final _FakePhotoRepository photos;
  final _FakeSampleRepository samples;
  final _FakePicker picker;
  final _FakeFileStore fileStore;

  Widget app(String initialLocation) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: <RouteBase>[
        GoRoute(path: '/pets', builder: (context, state) => _stub('PET_LIST')),
        GoRoute(
          path: '/pets/:petId/photos',
          builder: (context, state) => const AlbumTimelinePage(),
        ),
        GoRoute(
          path: '/photos/:photoId',
          builder: (context, state) => const PhotoDetailPage(),
        ),
        GoRoute(
          path: '/photos/:photoId/edit',
          builder: (context, state) => const PhotoEditPage(),
        ),
        GoRoute(
          path: '/photos/:photoId/delete',
          builder: (context, state) => const PhotoDeletePage(),
        ),
        GoRoute(
          path: '/upload/failed',
          builder: (context, state) => const UploadFailedPage(),
        ),
        GoRoute(
          path: '/pets/:petId/samples',
          builder: (context, state) => _stub('SAMPLES'),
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
        petRepositoryProvider.overrideWithValue(_FakePetRepository()),
        photoRepositoryProvider.overrideWithValue(photos),
        sampleRepositoryProvider.overrideWithValue(samples),
        galleryPickerProvider.overrideWithValue(picker),
        uploadFileStoreProvider.overrideWithValue(fileStore),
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
  late File pngFile;

  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('album_pages_test');
    pngFile = File('${dir.path}/picked.png');
    await pngFile.writeAsBytes(base64Decode(_pngBase64));
  });

  PickedImage picked() => PickedImage(
        path: pngFile.path,
        fileName: 'picked.png',
        sizeBytes: 68,
      );

  testWidgets('FIG.23 时间轴按月分组并展示范围、总数、日期角标与样本标', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    expect(find.text('按拍摄日期降序 · 2026.09 — 2026.11'), findsOneWidget);
    expect(find.text('共 6 张'), findsOneWidget);
    expect(find.text('2026 年 11 月'), findsOneWidget);
    expect(find.text('2026 年 10 月'), findsOneWidget);
    expect(find.text('2026 年 9 月'), findsOneWidget);
    expect(find.text('11.30'), findsOneWidget);
    expect(find.text('样本'), findsNWidgets(3));
    expect(find.byKey(const Key('album-photo-9001')), findsOneWidget);
    expect(find.byKey(const Key('album-photo-9005')), findsOneWidget);
  });

  testWidgets('FIG.23 标签切换：参考样本与我上传按角色过滤', (tester) async {
    _useTallView(tester);
    final adminHarness = _Harness();
    await tester.pumpWidget(adminHarness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-tab-samples')));
    await tester.pumpAndSettle();
    expect(find.text('共 3 张'), findsOneWidget);
    expect(find.byKey(const Key('album-photo-9001')), findsOneWidget);
    expect(find.byKey(const Key('album-photo-9004')), findsNothing);

    await tester.tap(find.byKey(const Key('album-tab-mine')));
    await tester.pumpAndSettle();
    expect(find.text('共 4 张'), findsOneWidget);
    expect(find.byKey(const Key('album-photo-9001')), findsOneWidget);
    expect(find.byKey(const Key('album-photo-9005')), findsNothing);

    final memberHarness = _Harness(role: 'MEMBER');
    await tester.pumpWidget(memberHarness.app('/pets/101/photos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('album-tab-mine')));
    await tester.pumpAndSettle();
    expect(find.text('共 2 张'), findsOneWidget);
    expect(find.byKey(const Key('album-photo-9004')), findsOneWidget);
    expect(find.byKey(const Key('album-photo-9001')), findsNothing);
  });

  testWidgets('FIG.23 点击照片进入详情', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-photo-9010')));
    await tester.pumpAndSettle();

    expect(find.byType(PhotoDetailPage), findsOneWidget);
    expect(find.text('照片 #9010'), findsOneWidget);
  });

  testWidgets('FIG.24 详情展示尺寸、大小、上传者，创建者可见编辑与删除', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/photos/9010'));
    await tester.pumpAndSettle();

    expect(find.text('照片 #9010'), findsOneWidget);
    expect(find.text('2026.11.28'), findsOneWidget);
    expect(find.text('2048×1536'), findsOneWidget);
    expect(find.text('1.1 MB'), findsOneWidget);
    expect(find.text('旧描述'), findsOneWidget);
    expect(find.text('小林'), findsOneWidget);
    expect(find.byKey(const Key('photo-detail-edit')), findsOneWidget);
    expect(find.byKey(const Key('photo-detail-delete')), findsOneWidget);
  });

  testWidgets('FIG.24 参考样本有徽标；非创建者成员无操作入口', (tester) async {
    _useTallView(tester);
    final adminHarness = _Harness();
    await tester.pumpWidget(adminHarness.app('/photos/9001'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('photo-detail-sample')), findsOneWidget);

    final memberHarness = _Harness(role: 'MEMBER');
    await tester.pumpWidget(memberHarness.app('/photos/9010'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('photo-detail-edit')), findsNothing);
    expect(find.byKey(const Key('photo-detail-delete')), findsNothing);
    expect(find.text('仅上传者或管理员可编辑、删除这张照片。'), findsOneWidget);
  });

  testWidgets('FIG.25 保存描述只提交变化字段并回到详情', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/photos/9010/edit'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('edit-description')),
      '换季掉了好多毛',
    );
    await tester.tap(find.byKey(const Key('edit-save')));
    await tester.pumpAndSettle();

    expect(harness.photos.updateCalls, 1);
    expect(harness.photos.lastChanges, <String, dynamic>{
      'description': '换季掉了好多毛',
    });
    expect(find.byType(PhotoDetailPage), findsOneWidget);
    expect(find.text('换季掉了好多毛'), findsOneWidget);
    expect(find.text('照片已更新'), findsOneWidget);
  });

  testWidgets('FIG.25 参考样本改归属被拦截并提示去样本页', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/photos/9001/edit'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit-sample-warning')), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-pet-102')));
    await tester.pumpAndSettle();
    expect(
      find.text('这张照片是参考样本，需先在样本页解除关联才能改归属。'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('edit-save')));
    await tester.pumpAndSettle();
    expect(find.text('照片已关联参考样本'), findsOneWidget);
    expect(harness.photos.updateCalls, 0);
    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();
  });

  testWidgets('FIG.26 普通照片确认删除后回到相册', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/photos/9010/delete'));
    await tester.pumpAndSettle();

    expect(find.text('删除这张照片？'), findsOneWidget);
    await tester.tap(find.byKey(const Key('photo-confirm-delete')));
    await tester.pumpAndSettle();

    expect(harness.photos.deleteCalls, 1);
    expect(find.byType(AlbumTimelinePage), findsOneWidget);
    expect(find.text('共 5 张'), findsOneWidget);
    expect(find.text('照片已删除'), findsOneWidget);
  });

  testWidgets('FIG.26 参考样本与无权限都不允许删除', (tester) async {
    _useTallView(tester);
    final adminHarness = _Harness();
    await tester.pumpWidget(adminHarness.app('/photos/9001/delete'));
    await tester.pumpAndSettle();
    expect(find.text('这张照片已关联参考样本'), findsOneWidget);
    expect(find.byKey(const Key('photo-goto-samples')), findsOneWidget);
    expect(find.byKey(const Key('photo-confirm-delete')), findsNothing);

    final memberHarness = _Harness(role: 'MEMBER');
    await tester.pumpWidget(memberHarness.app('/photos/9010/delete'));
    await tester.pumpAndSettle();
    expect(find.text('你没有操作权限'), findsOneWidget);
    expect(find.byKey(const Key('photo-confirm-delete')), findsNothing);
  });

  testWidgets('FIG.23 上传成功：按弹层选择提交并刷新相册', (tester) async {
    _useTallView(tester);
    final harness = _Harness(picked: picked());
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-upload')));
    await tester.pumpAndSettle();
    expect(find.text('上传照片'), findsOneWidget);
    expect(find.text('picked.png · 68 B'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('upload-description')),
      '第一次握手',
    );
    await tester.tap(find.byKey(const Key('upload-submit')));
    await tester.pumpAndSettle();

    expect(harness.picker.calls, 1);
    expect(harness.photos.uploadCalls, 1);
    expect(harness.photos.lastDescription, '第一次握手');
    expect(harness.photos.lastClientRequestId, isNotEmpty);
    expect(find.text('照片已上传'), findsOneWidget);
    expect(find.text('共 7 张'), findsOneWidget);
    expect(harness.fileStore.discarded, contains(pngFile.path));
  });

  testWidgets('FIG.27 上传失败进入队列，重试复用请求 ID 并成功', (tester) async {
    _useTallView(tester);
    final harness = _Harness(picked: picked());
    harness.photos.failUploads = 1;
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-upload')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('upload-submit')));
    await tester.pumpAndSettle();

    expect(find.byType(UploadFailedPage), findsOneWidget);
    expect(find.text('上次上传没有完成'), findsOneWidget);
    expect(find.text('文件过大或格式不支持'), findsOneWidget);
    expect(find.byKey(const Key('upload-failed-hint')), findsOneWidget);
    expect(find.text('picked.png · 68 B'), findsOneWidget);
    final firstRequestId = harness.photos.lastClientRequestId;

    await tester.tap(find.byKey(const Key('upload-retry')));
    await tester.pumpAndSettle();

    expect(harness.photos.uploadCalls, 2);
    expect(harness.photos.lastClientRequestId, firstRequestId);
    expect(find.byType(AlbumTimelinePage), findsOneWidget);
    expect(find.text('照片已上传'), findsOneWidget);
    expect(harness.fileStore.discarded, contains(pngFile.path));
  });

  testWidgets('FIG.27 放弃上传清空队列并返回相册', (tester) async {
    _useTallView(tester);
    final harness = _Harness(picked: picked());
    harness.photos.failUploads = 1;
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-upload')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('upload-submit')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('upload-discard')));
    await tester.pumpAndSettle();

    expect(find.byType(AlbumTimelinePage), findsOneWidget);
    expect(find.text('共 6 张'), findsOneWidget);
    expect(harness.fileStore.discarded, contains(pngFile.path));

    await tester.tap(find.byKey(const Key('album-upload')));
    await tester.pumpAndSettle();
    expect(find.text('上传照片'), findsOneWidget);
  });

  testWidgets('F-2 上传失败返回相册显示重试横幅，可回到失败页', (tester) async {
    _useTallView(tester);
    final harness = _Harness(picked: picked());
    harness.photos.failUploads = 1;
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-upload')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('upload-submit')));
    await tester.pumpAndSettle();
    expect(find.byType(UploadFailedPage), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(AlbumTimelinePage), findsOneWidget);
    expect(find.byKey(const Key('album-pending-banner')), findsOneWidget);
    expect(find.text('上次上传没有完成'), findsOneWidget);

    await tester.tap(find.byKey(const Key('album-pending-retry')));
    await tester.pumpAndSettle();

    expect(find.byType(UploadFailedPage), findsOneWidget);
    expect(find.byKey(const Key('upload-retry')), findsOneWidget);
  });

  testWidgets('F-2 存在未完成上传时再次上传先弹冲突提示', (tester) async {
    _useTallView(tester);
    final harness = _Harness(picked: picked());
    harness.photos.failUploads = 1;
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-upload')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('upload-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-upload')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('upload-pending-conflict')), findsOneWidget);
    expect(find.text('尚有未完成的上传'), findsOneWidget);
    expect(harness.picker.calls, 1);

    await tester.tap(find.text('去处理'));
    await tester.pumpAndSettle();

    expect(find.byType(UploadFailedPage), findsOneWidget);
    expect(find.byKey(const Key('upload-retry')), findsOneWidget);
  });

  testWidgets('F-2 冲突时放弃并继续会丢弃旧暂存并重新选图', (tester) async {
    _useTallView(tester);
    final harness = _Harness(picked: picked());
    harness.photos.failUploads = 1;
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-upload')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('upload-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-upload')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('放弃并继续'));
    await tester.pumpAndSettle();

    expect(harness.fileStore.discarded, contains(pngFile.path));
    expect(harness.picker.calls, 2);
    expect(find.text('上传照片'), findsOneWidget);
  });

  testWidgets('F-3 相册超过一页滚动到底逐页加载并以 total 计数', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    harness.photos.seedMany(75);
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    expect(find.text('共 81 张'), findsOneWidget);
    expect(find.text('全部 81'), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -2500));
      await tester.pumpAndSettle();
    }

    await tester.scrollUntilVisible(
      find.byKey(const Key('album-all-loaded')),
      800,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('已全部加载 · 共 81 张'), findsOneWidget);
    expect(harness.photos.timelineCalls, greaterThanOrEqualTo(3));
  });

  testWidgets('F-3 加载更多失败保留已加载内容并可重试', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    harness.photos.seedMany(75);
    harness.photos.failNextTimelinePageOnce = 1;
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('album-photo-9001')), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -2500));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('album-load-more')), findsOneWidget);
    expect(find.text('服务异常，请稍后重试'), findsOneWidget);

    await tester.tap(find.byKey(const Key('album-load-more')));
    await tester.pumpAndSettle();

    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -2500));
      await tester.pumpAndSettle();
    }
    await tester.scrollUntilVisible(
      find.byKey(const Key('album-all-loaded')),
      800,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('已全部加载 · 共 81 张'), findsOneWidget);
    expect(harness.photos.timelineCalls, greaterThanOrEqualTo(3));

    await tester.drag(find.byType(ListView), const Offset(0, 12000));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('album-photo-9001')), findsOneWidget);
  });

  testWidgets('F-3 我上传未全部加载时标记基于已加载', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    harness.photos.seedMany(75);
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('album-tab-mine')));
    await tester.pumpAndSettle();

    expect(find.text('我上传 28+'), findsOneWidget);
    expect(find.text('基于已加载 30 / 共 81 张'), findsOneWidget);
    expect(find.byKey(const Key('album-mine-based-on-loaded')), findsOneWidget);
  });

  testWidgets('F-3 参考样本分段计数取自样本接口并渲染样本数据', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101/photos'));
    await tester.pumpAndSettle();

    expect(find.text('参考样本 3'), findsOneWidget);

    await tester.tap(find.byKey(const Key('album-tab-samples')));
    await tester.pumpAndSettle();

    expect(find.text('与样本页一致 · 共 3 张'), findsOneWidget);
    expect(find.text('S-01'), findsOneWidget);
    expect(find.byKey(const Key('album-photo-9001')), findsOneWidget);
    expect(find.byKey(const Key('album-photo-9004')), findsNothing);
  });

  test('F-4 相册分页可加载超过服务端单页上限的 111 张', () async {
    final photos = _FakePhotoRepository()..seedMany(105);
    final container = ProviderContainer(
      overrides: <Override>[
        photoRepositoryProvider.overrideWithValue(photos),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(photoTimelineProvider(101), (_, __) {});
    addTearDown(sub.close);

    final first = await container.read(photoTimelineProvider(101).future);
    expect(first.photos.length, albumPageSize);
    expect(first.total, 111);
    expect(first.hasMore, isTrue);

    for (var i = 0; i < 5; i++) {
      final current = container.read(photoTimelineProvider(101)).requireValue;
      if (!current.hasMore) break;
      await container.read(photoTimelineProvider(101).notifier).loadMore();
    }

    final state = container.read(photoTimelineProvider(101)).requireValue;
    expect(state.photos.length, 111);
    expect(state.page, 4);
    expect(state.hasMore, isFalse);
    expect(state.loadMoreError, isNull);
  });
}
