import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_growth_app/core/mock/mock_control.dart';
import 'package:pet_growth_app/core/mock/mock_store.dart';
import 'package:pet_growth_app/data/models/models.dart';

/// 可复跑的 Mock 契约测试：直接驱动 MockStore，不经过界面。
void main() {
  late MockStore store;

  setUp(() {
    store = MockStore.forTest(seed: 7);
    MockControl.resetForTest();
  });

  MockHttpResponse call(
    String method,
    String path, {
    Map<String, dynamic>? data,
    Object? form,
    String? token,
    Map<String, dynamic>? query,
  }) {
    return store.handle(RequestOptions(
      path: path,
      method: method,
      data: form ?? data,
      queryParameters: query ?? const <String, dynamic>{},
      headers: <String, dynamic>{
        if (token != null) 'Authorization': 'Bearer $token',
      },
    ));
  }

  Map<String, dynamic> body(MockHttpResponse response) => response.body;

  int code(MockHttpResponse response) => body(response)['code'] as int;

  Map<String, dynamic> dataOf(MockHttpResponse response) =>
      Map<String, dynamic>.from(body(response)['data'] as Map);

  ({String access, String refresh, Map<String, dynamic> user}) login(
    String account,
    String password,
  ) {
    final response = call(
      'POST',
      '/api/v1/auth/login',
      data: <String, dynamic>{'account': account, 'password': password},
    );
    expect(code(response), 0, reason: 'login $account');
    final data = dataOf(response);
    return (
      access: data['accessToken'] as String,
      refresh: data['refreshToken'] as String,
      user: Map<String, dynamic>.from(data['user'] as Map),
    );
  }

  ({String access, String refresh}) register(String account) {
    final response = call(
      'POST',
      '/api/v1/auth/register',
      data: <String, dynamic>{
        'account': account,
        'password': 'abc12345',
        'nickname': '测试用户',
      },
    );
    expect(response.status, 201);
    expect(code(response), 0);
    final data = dataOf(response);
    return (
      access: data['accessToken'] as String,
      refresh: data['refreshToken'] as String,
    );
  }

  FormData uploadForm({
    required String clientRequestId,
    String petId = '101',
    String shotDate = '2026-11-29',
    String filename = 'a.jpg',
    int bytes = 1024,
    String? description,
  }) {
    return FormData.fromMap(<String, dynamic>{
      'petId': petId,
      'shotDate': shotDate,
      'clientRequestId': clientRequestId,
      if (description != null) 'description': description,
      'file': MultipartFile.fromBytes(
        Uint8List(bytes),
        filename: filename,
      ),
    });
  }

  Map<String, dynamic> upload(
    String token, {
    required String clientRequestId,
    String petId = '101',
    String shotDate = '2026-11-29',
    String filename = 'a.jpg',
    int bytes = 1024,
    String? description,
  }) {
    final response = call(
      'POST',
      '/api/v1/photos',
      token: token,
      form: uploadForm(
        clientRequestId: clientRequestId,
        petId: petId,
        shotDate: shotDate,
        filename: filename,
        bytes: bytes,
        description: description,
      ),
    );
    expect(
      response.status,
      anyOf(200, 201),
      reason: '上传应成功：${response.body}',
    );
    return dataOf(response);
  }

  group('登录', () {
    test('管理员与成员登录成功', () {
      final admin = login('13800001111', 'abc12345');
      expect(admin.user['id'], 1);
      expect(admin.user['nickname'], '小林');

      final member = login('13900002222', 'abc12345');
      expect(member.user['id'], 2);
      expect(member.user['nickname'], '阿May');
    });

    test('错误密码与不存在账号均返回 10002', () {
      final wrong = call(
        'POST',
        '/api/v1/auth/login',
        data: <String, dynamic>{'account': '13800001111', 'password': 'abcdefg1'},
      );
      expect(wrong.status, 401);
      expect(code(wrong), 10002);

      final missing = call(
        'POST',
        '/api/v1/auth/login',
        data: <String, dynamic>{'account': '13700009999', 'password': 'abc12345'},
      );
      expect(missing.status, 401);
      expect(code(missing), 10002);
    });

    test('重复注册返回 10001', () {
      final response = call(
        'POST',
        '/api/v1/auth/register',
        data: <String, dynamic>{
          'account': '13800001111',
          'password': 'abc12345',
        },
      );
      expect(response.status, 409);
      expect(code(response), 10001);
    });
  });

  group('令牌', () {
    test('401 后刷新成功，旧 refresh 轮换失效', () {
      final admin = login('13800001111', 'abc12345');

      MockControl.expireAccessOnce();
      final expired = call('GET', '/api/v1/pets', token: admin.access);
      expect(expired.status, 401);
      expect(code(expired), 10003);

      final refreshed = call(
        'POST',
        '/api/v1/auth/refresh',
        data: <String, dynamic>{'refreshToken': admin.refresh},
      );
      expect(code(refreshed), 0);
      final tokens = dataOf(refreshed);
      final newAccess = tokens['accessToken'] as String;
      final newRefresh = tokens['refreshToken'] as String;
      expect(newRefresh, isNot(admin.refresh));

      final reused = call(
        'POST',
        '/api/v1/auth/refresh',
        data: <String, dynamic>{'refreshToken': admin.refresh},
      );
      expect(code(reused), 10003);

      final pets = call('GET', '/api/v1/pets', token: newAccess);
      expect(code(pets), 0);
      expect((body(pets)['data'] as List).length, 2);
    });

    test('重启后自描述令牌仍可恢复身份（D1）', () {
      final admin = login('13800001111', 'abc12345');

      final restarted = MockStore.forTest(seed: 7);
      final response = restarted.handle(RequestOptions(
        path: '/api/v1/pets',
        method: 'GET',
        headers: <String, dynamic>{
          'Authorization': 'Bearer ${admin.access}',
        },
      ));
      expect(code(response), 0, reason: '重启后应能靠 token 字符串恢复身份');
      expect((body(response)['data'] as List).length, 2);
    });

    test('登出后旧令牌立即失效', () {
      final admin = login('13800001111', 'abc12345');
      final logout = call(
        'POST',
        '/api/v1/auth/logout',
        token: admin.access,
        data: <String, dynamic>{'refreshToken': admin.refresh},
      );
      expect(logout.status, 204);

      final pets = call('GET', '/api/v1/pets', token: admin.access);
      expect(pets.status, 401);
      expect(code(pets), 10003);

      final refresh = call(
        'POST',
        '/api/v1/auth/refresh',
        data: <String, dynamic>{'refreshToken': admin.refresh},
      );
      expect(code(refresh), 10003);
    });
  });

  group('权限与家庭约束', () {
    test('成员调管理员接口返回 40300', () {
      final member = login('13900002222', 'abc12345');
      final response =
          call('POST', '/api/v1/families/invite-code', token: member.access);
      expect(response.status, 403);
      expect(code(response), 40300);
    });

    test('唯一管理员退出返回 20004', () {
      final admin = login('13800001111', 'abc12345');
      final response =
          call('POST', '/api/v1/families/leave', token: admin.access);
      expect(response.status, 409);
      expect(code(response), 20004);
    });

    test('成员退出成功 204，后续请求返回 20008', () {
      final member = login('13900002222', 'abc12345');
      final leave =
          call('POST', '/api/v1/families/leave', token: member.access);
      expect(leave.status, 204);

      final pets = call('GET', '/api/v1/pets', token: member.access);
      expect(code(pets), 20008);
      final current =
          call('GET', '/api/v1/families/current', token: member.access);
      expect(code(current), 20008);
    });

    test('解散名称不匹配返回 20005，无效邀请码返回 20002', () {
      final admin = login('13800001111', 'abc12345');
      final dissolve = call(
        'POST',
        '/api/v1/families/dissolve',
        token: admin.access,
        data: <String, dynamic>{'confirmName': '错误名称'},
      );
      expect(dissolve.status, 422);
      expect(code(dissolve), 20005);

      final newcomer = register('13700000123');
      final join = call(
        'POST',
        '/api/v1/families/join',
        token: newcomer.access,
        data: <String, dynamic>{'inviteCode': 'NOPE00'},
      );
      expect(join.status, 422);
      expect(code(join), 20002);
    });

    test('转让后双方保持登录，角色即时生效（D2）', () {
      final admin = login('13800001111', 'abc12345');
      final member = login('13900002222', 'abc12345');

      final transfer = call(
        'POST',
        '/api/v1/families/members/2/transfer',
        token: admin.access,
      );
      expect(code(transfer), 0);

      final oldAdmin = call('GET', '/api/v1/pets', token: admin.access);
      expect(code(oldAdmin), 0, reason: '转让不应吊销调用者令牌');

      final newAdminCurrent =
          call('GET', '/api/v1/families/current', token: member.access);
      expect(code(newAdminCurrent), 0);
      expect(dataOf(newAdminCurrent)['myRole'], 'ADMIN');

      final oldAdminCurrent =
          call('GET', '/api/v1/families/current', token: admin.access);
      expect(code(oldAdminCurrent), 0);
      expect(dataOf(oldAdminCurrent)['myRole'], 'MEMBER');

      final forbidden =
          call('POST', '/api/v1/families/invite-code', token: admin.access);
      expect(code(forbidden), 40300);
    });

    test('被移除成员令牌有效但返回 20008；解散后返回 20007', () {
      final admin = login('13800001111', 'abc12345');
      final member = login('13900002222', 'abc12345');

      final remove = call(
        'DELETE',
        '/api/v1/families/members/2',
        token: admin.access,
      );
      expect(remove.status, 204);

      final removedPets = call('GET', '/api/v1/pets', token: member.access);
      expect(code(removedPets), 20008);
      final removedCurrent =
          call('GET', '/api/v1/families/current', token: member.access);
      expect(code(removedCurrent), 20008);

      final dissolve = call(
        'POST',
        '/api/v1/families/dissolve',
        token: admin.access,
        data: <String, dynamic>{'confirmName': '小院一家'},
      );
      expect(dissolve.status, 204);

      final dissolved = call('GET', '/api/v1/pets', token: admin.access);
      expect(code(dissolved), 20007);
    });

    test('无家庭用户可创建家庭并拿到 myRole', () {
      final newcomer = register('13700000456');
      expect(call('GET', '/api/v1/families/current', token: newcomer.access).status, 404);

      final create = call(
        'POST',
        '/api/v1/families',
        token: newcomer.access,
        data: <String, dynamic>{'name': '新家'},
      );
      expect(create.status, 201);
      expect(dataOf(create)['myRole'], 'ADMIN');

      final current =
          call('GET', '/api/v1/families/current', token: newcomer.access);
      expect(code(current), 0);
      expect(dataOf(current)['myRole'], 'ADMIN');
    });
  });

  group('上传与照片', () {
    test('上传 ID 不与种子冲突，按返回 ID 可查到同一宠物', () {
      final admin = login('13800001111', 'abc12345');
      final photo = upload(admin.access, clientRequestId: 'req-b-r1');
      final id = photo['id'] as int;
      expect(id, greaterThanOrEqualTo(9049));
      expect(photo['petId'], 101);

      final detail = call('GET', '/api/v1/photos/$id', token: admin.access);
      expect(code(detail), 0);
      final fetched = dataOf(detail);
      expect(fetched['id'], id);
      expect(fetched['petId'], 101);
    });

    test('clientRequestId 幂等返回同一照片', () {
      final admin = login('13800001111', 'abc12345');
      final first = upload(admin.access, clientRequestId: 'req-idem');
      final second = upload(admin.access, clientRequestId: 'req-idem');
      expect(second['id'], first['id']);
    });

    test('上传校验：超大、非法扩展名、非法日期', () {
      final admin = login('13800001111', 'abc12345');

      final tooLarge = call(
        'POST',
        '/api/v1/photos',
        token: admin.access,
        form: uploadForm(
          clientRequestId: 'req-big',
          bytes: 10 * 1024 * 1024 + 1,
        ),
      );
      expect(tooLarge.status, 422);
      expect(code(tooLarge), 50201);

      final badExt = call(
        'POST',
        '/api/v1/photos',
        token: admin.access,
        form: uploadForm(clientRequestId: 'req-gif', filename: 'a.gif'),
      );
      expect(badExt.status, 422);
      expect(code(badExt), 50201);

      final badDate = call(
        'POST',
        '/api/v1/photos',
        token: admin.access,
        form: uploadForm(clientRequestId: 'req-date', shotDate: '2026-02-30'),
      );
      expect(badDate.status, 400);
      expect(code(badDate), 10005);

      final longDesc = call(
        'POST',
        '/api/v1/photos',
        token: admin.access,
        form: uploadForm(
          clientRequestId: 'req-desc',
          description: 'x' * 301,
        ),
      );
      expect(code(longDesc), 10005);
    });

    test('照片分页与排序方向生效', () {
      final admin = login('13800001111', 'abc12345');

      final page2 = call(
        'GET',
        '/api/v1/pets/101/photos',
        token: admin.access,
        query: <String, dynamic>{'page': '2', 'size': '10'},
      );
      expect(code(page2), 0);
      final page2Data = dataOf(page2);
      expect(page2Data['total'], 45);
      expect(page2Data['page'], 2);
      expect(page2Data['size'], 10);
      expect((page2Data['list'] as List).length, 10);

      final asc = call(
        'GET',
        '/api/v1/pets/101/photos',
        token: admin.access,
        query: <String, dynamic>{'sort': 'shotDate,asc', 'size': '1'},
      );
      final ascFirst = (dataOf(asc)['list'] as List).first as Map;
      expect(ascFirst['shotDate'], '2026-09-01');

      final desc = call(
        'GET',
        '/api/v1/pets/101/photos',
        token: admin.access,
        query: <String, dynamic>{'sort': 'shotDate,desc', 'size': '1'},
      );
      final descFirst = (dataOf(desc)['list'] as List).first as Map;
      expect(descFirst['shotDate'], '2026-11-30');

      final invalidField = call(
        'GET',
        '/api/v1/pets/101/photos',
        token: admin.access,
        query: <String, dynamic>{'sort': 'foo,desc'},
      );
      expect(code(invalidField), 10005);

      final invalidDirection = call(
        'GET',
        '/api/v1/pets/101/photos',
        token: admin.access,
        query: <String, dynamic>{'sort': 'shotDate,sideways'},
      );
      expect(code(invalidDirection), 10005);
    });
  });

  group('样本', () {
    test('重复登记 50002；关联样本的照片改归属/删除 50003', () {
      final admin = login('13800001111', 'abc12345');

      final duplicate = call(
        'POST',
        '/api/v1/pets/101/samples',
        token: admin.access,
        data: <String, dynamic>{'photoId': 9001},
      );
      expect(duplicate.status, 409);
      expect(code(duplicate), 50002);

      final patch = call(
        'PATCH',
        '/api/v1/photos/9001',
        token: admin.access,
        data: <String, dynamic>{'petId': 102},
      );
      expect(patch.status, 409);
      expect(code(patch), 50003);

      final deletePhoto =
          call('DELETE', '/api/v1/photos/9001', token: admin.access);
      expect(deletePhoto.status, 409);
      expect(code(deletePhoto), 50003);
    });

    test('删除样本幂等 204（含跨家庭/不存在）', () {
      final admin = login('13800001111', 'abc12345');
      final first = call('DELETE', '/api/v1/samples/501', token: admin.access);
      expect(first.status, 204);
      final again = call('DELETE', '/api/v1/samples/501', token: admin.access);
      expect(again.status, 204);
      final ghost = call('DELETE', '/api/v1/samples/999999', token: admin.access);
      expect(ghost.status, 204);
    });

    test('普通成员删除他人创建的样本返回 40300', () {
      final member = login('13900002222', 'abc12345');
      // 501 由管理员（小林）创建，成员无权删除。
      final response =
          call('DELETE', '/api/v1/samples/501', token: member.access);
      expect(response.status, 403);
      expect(code(response), 40300);
    });
  });

  group('日记与日期', () {
    test('日记分页 total 正确', () {
      final admin = login('13800001111', 'abc12345');
      final response = call(
        'GET',
        '/api/v1/pets/101/diaries',
        token: admin.access,
        query: <String, dynamic>{'page': '1', 'size': '2'},
      );
      expect(code(response), 0);
      final page = dataOf(response);
      expect(page['total'], 4);
      expect((page['list'] as List).length, 2);
    });

    test('非法日期被拒绝，合法日期通过', () {
      final admin = login('13800001111', 'abc12345');

      final invalid = call(
        'POST',
        '/api/v1/pets',
        token: admin.access,
        data: <String, dynamic>{
          'name': '测试猫',
          'type': '猫',
          'birthDate': '2026-02-30',
        },
      );
      expect(invalid.status, 400);
      expect(code(invalid), 10005);

      final valid = call(
        'POST',
        '/api/v1/pets',
        token: admin.access,
        data: <String, dynamic>{
          'name': '测试猫',
          'type': '猫',
          'birthDate': '2026-02-28',
        },
      );
      expect(valid.status, 201);
      expect(code(valid), 0);
    });
  });

  group('日记 CRUD（E-2）', () {
    test('创建日记返回 201 并自动记录作者、去除首尾空白', () {
      final admin = login('13800001111', 'abc12345');
      final response = call(
        'POST',
        '/api/v1/diaries',
        token: admin.access,
        data: <String, dynamic>{'petId': 101, 'content': '  新日记正文  '},
      );
      expect(response.status, 201);
      expect(code(response), 0);
      final diary = Diary.fromJson(dataOf(response));
      expect(diary.petId, 101);
      expect(diary.content, '新日记正文');
      expect(diary.createdBy, 1);
      expect(diary.createdByName, '小林');
      expect(diary.createdByActive, isTrue);
      expect(diary.truncated, isNull);
    });

    test('创建日记内容为空或超长返回 10005', () {
      final admin = login('13800001111', 'abc12345');

      final empty = call(
        'POST',
        '/api/v1/diaries',
        token: admin.access,
        data: <String, dynamic>{'petId': 101, 'content': '   '},
      );
      expect(empty.status, 400);
      expect(code(empty), 10005);

      final tooLong = call(
        'POST',
        '/api/v1/diaries',
        token: admin.access,
        data: <String, dynamic>{'petId': 101, 'content': 'a' * 2001},
      );
      expect(tooLong.status, 400);
      expect(code(tooLong), 10005);
    });

    test('更新日记：本人/管理员可改，他人禁止 40300', () {
      final admin = login('13800001111', 'abc12345');
      final updated = call(
        'PATCH',
        '/api/v1/diaries/7001',
        token: admin.access,
        data: <String, dynamic>{'content': '管理员修改后的内容'},
      );
      expect(code(updated), 0);
      final diary = Diary.fromJson(dataOf(updated));
      expect(diary.content, '管理员修改后的内容');
      expect(
        diary.updatedAt.isAfter(diary.createdAt),
        isTrue,
        reason: '更新后 updatedAt 应晚于 createdAt',
      );

      final member = login('13900002222', 'abc12345');
      final forbidden = call(
        'PATCH',
        '/api/v1/diaries/7001',
        token: member.access,
        data: <String, dynamic>{'content': '想改别人的'},
      );
      expect(forbidden.status, 403);
      expect(code(forbidden), 40300);

      final own = call(
        'PATCH',
        '/api/v1/diaries/7002',
        token: member.access,
        data: <String, dynamic>{'content': '改自己的日记'},
      );
      expect(code(own), 0);
      expect(Diary.fromJson(dataOf(own)).content, '改自己的日记');
    });

    test('删除日记：本人 204，删除后详情 50004', () {
      final member = login('13900002222', 'abc12345');
      final deleted = call('DELETE', '/api/v1/diaries/7002', token: member.access);
      expect(deleted.status, 204);

      final gone = call('GET', '/api/v1/diaries/7002', token: member.access);
      expect(gone.status, 404);
      expect(code(gone), 50004);
    });

    test('成员删除他人日记返回 40300，不存在的日记返回 50004', () {
      final member = login('13900002222', 'abc12345');
      final forbidden =
          call('DELETE', '/api/v1/diaries/7001', token: member.access);
      expect(forbidden.status, 403);
      expect(code(forbidden), 40300);

      final ghost = call('GET', '/api/v1/diaries/999999', token: member.access);
      expect(ghost.status, 404);
      expect(code(ghost), 50004);
    });
  });

  group('宠物档案 CRUD', () {
    test('普通成员也可创建宠物（契约 §4.2），返回 201', () {
      final member = login('13900002222', 'abc12345');
      final response = call(
        'POST',
        '/api/v1/pets',
        token: member.access,
        data: <String, dynamic>{
          'name': '阿May的兔子',
          'type': '兔',
          'breed': '垂耳兔',
        },
      );
      expect(response.status, 201);
      expect(code(response), 0);
      final pet = Pet.fromJson(dataOf(response));
      expect(pet.name, '阿May的兔子');
      expect(pet.type, '兔');
      expect(pet.breed, '垂耳兔');
      expect(pet.avatarUrl, isNull);
    });

    test('普通成员修改宠物返回 40300', () {
      final member = login('13900002222', 'abc12345');
      final response = call(
        'PATCH',
        '/api/v1/pets/101',
        token: member.access,
        data: <String, dynamic>{'note': '想改备注'},
      );
      expect(response.status, 403);
      expect(code(response), 40300);
    });

    test('管理员部分更新只改提交字段，未知宠物返回 30001', () {
      final admin = login('13800001111', 'abc12345');
      final patch = call(
        'PATCH',
        '/api/v1/pets/101',
        token: admin.access,
        data: <String, dynamic>{'note': '新备注'},
      );
      expect(code(patch), 0);
      final pet = Pet.fromJson(dataOf(patch));
      expect(pet.id, 101);
      expect(pet.name, '咪咪');
      expect(pet.note, '新备注');

      final missing =
          call('GET', '/api/v1/pets/99999', token: admin.access);
      expect(missing.status, 404);
      expect(code(missing), 30001);
    });
  });

  group('照片详情与权限（E-1）', () {
    test('跨家庭查看照片返回 50001', () {
      final newcomer = register('13700000789');
      final create = call(
        'POST',
        '/api/v1/families',
        token: newcomer.access,
        data: <String, dynamic>{'name': '另一家'},
      );
      expect(create.status, 201);

      final response =
          call('GET', '/api/v1/photos/9001', token: newcomer.access);
      expect(response.status, 404);
      expect(code(response), 50001);
    });

    test('成员修改/删除他人照片返回 40300', () {
      final member = login('13900002222', 'abc12345');

      final patch = call(
        'PATCH',
        '/api/v1/photos/9002',
        token: member.access,
        data: <String, dynamic>{'description': '改一下'},
      );
      expect(patch.status, 403);
      expect(code(patch), 40300);

      final remove = call('DELETE', '/api/v1/photos/9002', token: member.access);
      expect(remove.status, 403);
      expect(code(remove), 40300);
    });

    test('改归属到不存在的宠物返回 30001', () {
      final admin = login('13800001111', 'abc12345');
      final response = call(
        'PATCH',
        '/api/v1/photos/9006',
        token: admin.access,
        data: <String, dynamic>{'petId': 9999},
      );
      expect(response.status, 404);
      expect(code(response), 30001);
    });

    test('删除非样本照片返回 204，再查为 50001', () {
      final admin = login('13800001111', 'abc12345');
      final remove = call('DELETE', '/api/v1/photos/9006', token: admin.access);
      expect(remove.status, 204);

      final gone = call('GET', '/api/v1/photos/9006', token: admin.access);
      expect(gone.status, 404);
      expect(code(gone), 50001);
    });

    test('一次性上传失败开关返回 50201，同 ID 重试成功', () {
      final admin = login('13800001111', 'abc12345');

      MockControl.failNextUploadOnce();
      final failed = call(
        'POST',
        '/api/v1/photos',
        token: admin.access,
        form: uploadForm(clientRequestId: 'req-once'),
      );
      expect(failed.status, 422);
      expect(code(failed), 50201);

      final photo = upload(admin.access, clientRequestId: 'req-once');
      expect(photo['id'], greaterThanOrEqualTo(9049));
    });
  });

  group('接口响应可反序列化', () {
    test('GET /families/current 可解析为 FamilyCurrent（可空时间字段缺省）', () {
      final admin = login('13800001111', 'abc12345');
      final response =
          call('GET', '/api/v1/families/current', token: admin.access);
      expect(code(response), 0);

      final current = FamilyCurrent.fromJson(dataOf(response));
      expect(current.family.id, 10);
      expect(current.family.inviteExpiresAt, isNotNull);
      expect(current.family.dissolvedAt, isNull);
      expect(current.members, hasLength(2));
      expect(current.myRole, 'ADMIN');
    });

    test('GET /pets 可解析为 Pet（avatarUrl 恒为 null）', () {
      final admin = login('13800001111', 'abc12345');
      final response = call('GET', '/api/v1/pets', token: admin.access);
      expect(code(response), 0);
      final pets = (body(response)['data'] as List)
          .map((item) => Pet.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
      expect(pets.map((p) => p.id), containsAll(<int>[101, 102]));
      expect(pets.every((p) => p.avatarUrl == null), isTrue);
    });
  });
}
