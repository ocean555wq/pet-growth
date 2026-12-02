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
import 'package:pet_growth_app/data/repositories/diary_repository.dart';
import 'package:pet_growth_app/data/repositories/family_repository.dart';
import 'package:pet_growth_app/data/repositories/pet_repository.dart';
import 'package:pet_growth_app/features/diary/diary_pages.dart';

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
    103: Pet(
      id: 103,
      name: '团子',
      type: '兔',
      sampleCount: 0,
      recognizable: false,
      createdAt: DateTime(2026, 11, 2, 10, 8),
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

class _FakeDiaryRepository implements DiaryRepository {
  _FakeDiaryRepository({required this.role}) {
    _seed(7001, 101, 1, '小林', '咪咪今天第一次主动跳上窗台晒太阳，尾巴晃了一下午。',
        DateTime(2026, 11, 5, 20, 30));
    _seed(7003, 101, 1, '小林', '带咪咪去打第三针疫苗，很乖。', DateTime(2026, 11, 13, 20, 30),
        updatedAt: DateTime(2026, 11, 14, 9));
    _seed(7005, 101, 1, '小林', '咪咪最近掉毛有点多，把猫窝洗了。', DateTime(2026, 11, 21, 20, 30));
    _seed(7002, 102, 2, '阿May', '旺财打雷的时候躲到沙发底下。', DateTime(2026, 11, 9, 20, 30));
    _seed(7004, 102, 2, '阿May', '旺财学会了新指令「握手」。', DateTime(2026, 11, 17, 20, 30));
  }

  final String role;
  final Map<int, Diary> diaries = <int, Diary>{};
  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  String? lastContent;
  int? lastPetId;
  int _nextId = 7100;

  int get _myUserId => role == 'ADMIN' ? 1 : 2;

  void seedMany(int count) {
    for (var i = 1; i <= count; i++) {
      _seed(
        7200 + i,
        101,
        1,
        '小林',
        '补充日记 $i',
        DateTime(2026, 10, 1).subtract(Duration(days: i)),
      );
    }
  }

  void _seed(
    int id,
    int petId,
    int createdBy,
    String name,
    String content,
    DateTime createdAt, {
    DateTime? updatedAt,
  }) {
    diaries[id] = Diary(
      id: id,
      petId: petId,
      content: content,
      createdBy: createdBy,
      createdByName: name,
      createdByActive: true,
      createdAt: createdAt,
      updatedAt: updatedAt ?? createdAt,
    );
  }

  @override
  Future<Result<DiaryPage>> list(
    int petId, {
    int page = 1,
    int size = 20,
  }) async {
    final all = diaries.values.where((d) => d.petId == petId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final start = (page - 1) * size;
    final list = start >= all.length
        ? <Diary>[]
        : all.sublist(start, math.min(start + size, all.length));
    return Result.success(
      DiaryPage(list: list, total: all.length, page: page, size: size),
    );
  }

  @override
  Future<Result<Diary>> create(int petId, String content) async {
    createCalls++;
    lastPetId = petId;
    lastContent = content;
    final now = DateTime(2026, 12, 1, 12);
    final diary = Diary(
      id: _nextId++,
      petId: petId,
      content: content,
      createdBy: _myUserId,
      createdByName: role == 'ADMIN' ? '小林' : '阿May',
      createdByActive: true,
      createdAt: now,
      updatedAt: now,
    );
    diaries[diary.id] = diary;
    return Result.success(diary);
  }

  @override
  Future<Result<Diary>> detail(int diaryId) async {
    final diary = diaries[diaryId];
    if (diary == null) {
      return Result.failure(const ApiException(code: ErrorCode.diaryNotFound));
    }
    return Result.success(diary);
  }

  @override
  Future<Result<Diary>> update(int diaryId, String content) async {
    updateCalls++;
    lastContent = content;
    final diary = diaries[diaryId];
    if (diary == null) {
      return Result.failure(const ApiException(code: ErrorCode.diaryNotFound));
    }
    if (role != 'ADMIN' && diary.createdBy != _myUserId) {
      return Result.failure(const ApiException(code: ErrorCode.forbidden));
    }
    final updated = diary.copyWith(
      content: content,
      updatedAt: DateTime(2026, 12, 1, 13),
    );
    diaries[diaryId] = updated;
    return Result.success(updated);
  }

  @override
  Future<Result<bool>> delete(int diaryId) async {
    deleteCalls++;
    final diary = diaries[diaryId];
    if (diary == null) {
      return Result.failure(const ApiException(code: ErrorCode.diaryNotFound));
    }
    if (role != 'ADMIN' && diary.createdBy != _myUserId) {
      return Result.failure(const ApiException(code: ErrorCode.forbidden));
    }
    diaries.remove(diaryId);
    return Result.success(true);
  }
}

Widget _stub(String label) => Scaffold(body: Center(child: Text(label)));

class _Harness {
  _Harness({this.role = 'ADMIN'}) : diaries = _FakeDiaryRepository(role: role);

  final String role;
  final _FakeDiaryRepository diaries;

  Widget app(String initialLocation) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: <RouteBase>[
        GoRoute(path: '/pets', builder: (context, state) => _stub('PET_LIST')),
        GoRoute(
          path: '/pets/:petId/diaries',
          builder: (context, state) => const DiaryListPage(),
        ),
        GoRoute(
          path: '/pets/:petId/photos',
          builder: (context, state) => _stub('ALBUM'),
        ),
        GoRoute(
          path: '/diaries/new',
          builder: (context, state) => const DiaryCreatePage(),
        ),
        GoRoute(
          path: '/diaries/quick',
          builder: (context, state) => const DiaryQuickPage(),
        ),
        GoRoute(
          path: '/diaries/:diaryId',
          builder: (context, state) => const DiaryDetailPage(),
        ),
        GoRoute(
          path: '/diaries/:diaryId/delete',
          builder: (context, state) => const DiaryDeletePage(),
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
        diaryRepositoryProvider.overrideWithValue(diaries),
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
  testWidgets('FIG.28 列表倒序展示日期、预览与作者，管理员可见可编辑标记', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101/diaries'));
    await tester.pumpAndSettle();

    expect(find.text('按创建时间倒序 · 共 3 篇'), findsOneWidget);
    expect(find.text('2026.11.21 · 周六 20:30'), findsOneWidget);
    expect(find.text('咪咪最近掉毛有点多，把猫窝洗了。'), findsOneWidget);
    expect(find.byKey(const Key('diary-card-7001')), findsOneWidget);
    expect(find.byKey(const Key('diary-card-7003')), findsOneWidget);
    expect(find.byKey(const Key('diary-card-7005')), findsOneWidget);
    expect(find.text('可编辑'), findsNWidgets(3));
  });

  testWidgets('FIG.28 无日记时展示空态', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/103/diaries'));
    await tester.pumpAndSettle();

    expect(find.text('还没有日记'), findsOneWidget);
    expect(find.byKey(const Key('diary-empty')), findsOneWidget);
  });

  testWidgets('FIG.28 成员在他人宠物下无编辑标记，在自己的日记上可见', (tester) async {
    _useTallView(tester);
    final harness = _Harness(role: 'MEMBER');

    await tester.pumpWidget(harness.app('/pets/101/diaries'));
    await tester.pumpAndSettle();
    expect(find.text('可编辑'), findsNothing);

    await tester.pumpWidget(harness.app('/pets/102/diaries'));
    await tester.pumpAndSettle();
    expect(find.text('可编辑'), findsNWidgets(2));
  });

  testWidgets('FIG.29 写日记保存后回到列表并刷新', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101/diaries'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('diary-write')));
    await tester.pumpAndSettle();
    expect(find.text('写日记'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('diary-content')),
      '  今天给咪咪换了新猫砂盆。  ',
    );
    await tester.tap(find.byKey(const Key('diary-save')));
    await tester.pumpAndSettle();

    expect(harness.diaries.createCalls, 1);
    expect(harness.diaries.lastPetId, 101);
    expect(harness.diaries.lastContent, '今天给咪咪换了新猫砂盆。');
    expect(find.byType(DiaryListPage), findsOneWidget);
    expect(find.text('已保存日记'), findsOneWidget);
    expect(find.text('按创建时间倒序 · 共 4 篇'), findsOneWidget);
  });

  testWidgets('FIG.29 内容为空时拦截提交', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101/diaries'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('diary-write')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('diary-save')));
    await tester.pumpAndSettle();

    expect(harness.diaries.createCalls, 0);
    expect(find.text('请填写内容'), findsOneWidget);
    expect(find.byKey(const Key('diary-save')), findsOneWidget);
  });

  testWidgets('FIG.29 编辑日报预填内容，保存后调用更新', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/diaries/7003'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('diary-edit')));
    await tester.pumpAndSettle();
    expect(find.text('编辑日记'), findsOneWidget);
    expect(find.text('带咪咪去打第三针疫苗，很乖。'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('diary-content')),
      '带咪咪打疫苗后睡了一路。',
    );
    await tester.tap(find.byKey(const Key('diary-save')));
    await tester.pumpAndSettle();

    expect(harness.diaries.updateCalls, 1);
    expect(harness.diaries.lastContent, '带咪咪打疫苗后睡了一路。');
    expect(find.byType(DiaryDetailPage), findsOneWidget);
    expect(find.text('日记已更新'), findsOneWidget);
    expect(find.text('带咪咪打疫苗后睡了一路。'), findsOneWidget);
  });

  testWidgets('FIG.29 成员编辑他人日记被拒绝并提示无权限', (tester) async {
    _useTallView(tester);
    final harness = _Harness(role: 'MEMBER');
    await tester.pumpWidget(harness.app('/diaries/new?id=7001'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('diary-content')), '改动');
    await tester.tap(find.byKey(const Key('diary-save')));
    await tester.pumpAndSettle();

    expect(harness.diaries.updateCalls, 1);
    expect(find.text('你没有操作权限'), findsOneWidget);
    expect(find.byKey(const Key('diary-save')), findsOneWidget);
  });

  testWidgets('FIG.30 详情展示日期、正文、作者与本人记录，管理员有编辑删除', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/diaries/7001'));
    await tester.pumpAndSettle();

    expect(find.text('2026年11月05日 周四 20:30'), findsOneWidget);
    expect(
      find.text('咪咪今天第一次主动跳上窗台晒太阳，尾巴晃了一下午。'),
      findsOneWidget,
    );
    expect(find.text('小林'), findsOneWidget);
    expect(find.text('本人记录'), findsOneWidget);
    expect(find.byKey(const Key('diary-edit-top')), findsOneWidget);
    expect(find.byKey(const Key('diary-edit')), findsOneWidget);
    expect(find.byKey(const Key('diary-delete')), findsOneWidget);
    expect(find.byKey(const Key('diary-goto-album')), findsOneWidget);
    expect(find.textContaining('同一天'), findsNothing);
  });

  testWidgets('FIG.30 成员在他人日记详情无操作入口，仍可去看相册', (tester) async {
    _useTallView(tester);
    final harness = _Harness(role: 'MEMBER');
    await tester.pumpWidget(harness.app('/diaries/7001'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('diary-edit-top')), findsNothing);
    expect(find.byKey(const Key('diary-edit')), findsNothing);
    expect(find.byKey(const Key('diary-delete')), findsNothing);
    expect(find.text('仅创建者或管理员可编辑、删除这篇日记。'), findsOneWidget);
    expect(find.byKey(const Key('diary-goto-album')), findsOneWidget);

    await tester.tap(find.byKey(const Key('diary-goto-album')));
    await tester.pumpAndSettle();
    expect(find.text('ALBUM'), findsOneWidget);
  });

  testWidgets('FIG.30 他人日记不显示本人记录，展示成员角色', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/diaries/7002'));
    await tester.pumpAndSettle();

    expect(find.text('本人记录'), findsNothing);
    expect(find.text('成员'), findsOneWidget);
    expect(find.text('阿May'), findsOneWidget);
  });

  testWidgets('FIG.30 日记不存在时展示错误态', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/diaries/9999'));
    await tester.pumpAndSettle();

    expect(find.text('日记不存在或已删除'), findsWidgets);
  });

  testWidgets('FIG.31 快速写日记以弹层展示并保存', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/pets/101/diaries'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('diary-quick')));
    await tester.pumpAndSettle();
    expect(find.text('今天记点什么？'), findsOneWidget);
    expect(find.textContaining('给咪咪'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('quick-content')), '午后晒了会太阳。');
    await tester.tap(find.byKey(const Key('quick-save')));
    await tester.pumpAndSettle();

    expect(harness.diaries.createCalls, 1);
    expect(harness.diaries.lastPetId, 101);
    expect(harness.diaries.lastContent, '午后晒了会太阳。');
    expect(find.byType(DiaryListPage), findsOneWidget);
    expect(find.text('已保存日记'), findsOneWidget);
    expect(find.text('按创建时间倒序 · 共 4 篇'), findsOneWidget);
  });

  testWidgets('FIG.32 确认删除后回到列表且日记减少', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    await tester.pumpWidget(harness.app('/diaries/7001/delete'));
    await tester.pumpAndSettle();

    expect(find.text('删除这篇日记？'), findsOneWidget);
    expect(find.text('删除后无法恢复。相册里同一天的照片不受影响。'), findsOneWidget);

    await tester.tap(find.byKey(const Key('diary-confirm-delete')));
    await tester.pumpAndSettle();

    expect(harness.diaries.deleteCalls, 1);
    expect(find.byType(DiaryListPage), findsOneWidget);
    expect(find.text('日记已删除'), findsOneWidget);
    expect(find.text('按创建时间倒序 · 共 2 篇'), findsOneWidget);
    expect(find.byKey(const Key('diary-card-7001')), findsNothing);
  });

  testWidgets('FIG.32 成员删除他人日记显示无权限', (tester) async {
    _useTallView(tester);
    final harness = _Harness(role: 'MEMBER');
    await tester.pumpWidget(harness.app('/diaries/7001/delete'));
    await tester.pumpAndSettle();

    expect(find.text('你没有操作权限'), findsOneWidget);
    expect(find.byKey(const Key('diary-confirm-delete')), findsNothing);
    expect(find.byKey(const Key('diary-keep')), findsNothing);
  });

  testWidgets('F-3 日记超过一页时滚动加载下一页并以 total 计数', (tester) async {
    _useTallView(tester);
    final harness = _Harness();
    harness.diaries.seedMany(32);
    await tester.pumpWidget(harness.app('/pets/101/diaries'));
    await tester.pumpAndSettle();

    expect(find.text('按创建时间倒序 · 共 35 篇'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -2500));
      await tester.pumpAndSettle();
    }

    await tester.scrollUntilVisible(
      find.byKey(const Key('diary-card-7232')),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('diary-card-7232')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('diary-all-loaded')),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('已全部加载 · 共 35 篇'), findsOneWidget);
  });
}
