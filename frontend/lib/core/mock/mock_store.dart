import 'dart:math';

import 'package:dio/dio.dart';

import '../../data/models/models.dart';
import '../api_path.dart';
import '../error_code.dart';
import 'mock_control.dart';

class MockHttpResponse {
  const MockHttpResponse(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;
}

class _MockUser {
  _MockUser({
    required this.id,
    required this.account,
    required this.password,
    required this.nickname,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final String account;
  final String password;
  final String? nickname;
  int status;
  final DateTime createdAt;
}

class _MockFamily {
  _MockFamily({
    required this.id,
    required this.name,
    required this.status,
    required this.inviteCode,
    required this.inviteExpiresAt,
    required this.inviteRemainingUses,
    required this.createdAt,
  });

  final int id;
  final String name;
  int status;
  String inviteCode;
  DateTime inviteExpiresAt;
  int inviteRemainingUses;
  DateTime? dissolvedAt;
  final DateTime createdAt;
}

class _MockMembership {
  _MockMembership({
    required this.familyId,
    required this.userId,
    required this.role,
    required this.joinedAt,
  });

  final int familyId;
  final int userId;
  String role;
  final DateTime joinedAt;
  bool isDeleted = false;
}

class _MockPet {
  _MockPet({
    required this.id,
    required this.familyId,
    required this.name,
    required this.type,
    required this.breed,
    required this.birthDate,
    required this.note,
    required this.createdAt,
    required this.createdBy,
  });

  final int id;
  final int familyId;
  String name;
  String type;
  String? breed;
  DateTime? birthDate;
  String? note;
  final DateTime createdAt;
  final int createdBy;
}

class _MockPhoto {
  _MockPhoto({
    required this.id,
    required this.petId,
    required this.url,
    required this.thumbUrl,
    required this.shotDate,
    required this.description,
    required this.sizeBytes,
    required this.createdBy,
    required this.createdAt,
    this.clientRequestId,
    this.width,
    this.height,
  });

  final int id;
  int petId;
  String url;
  String thumbUrl;
  DateTime shotDate;
  String? description;
  int sizeBytes;
  int? width;
  int? height;
  final int createdBy;
  final DateTime createdAt;
  final String? clientRequestId;
}

class _MockSample {
  _MockSample({
    required this.id,
    required this.petId,
    required this.photoId,
    required this.createdAt,
    required this.createdBy,
  });

  final int id;
  final int petId;
  final int photoId;
  final DateTime createdAt;
  final int createdBy;
}

class _MockDiary {
  _MockDiary({
    required this.id,
    required this.petId,
    required this.content,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int petId;
  String content;
  final int createdBy;
  final DateTime createdAt;
  DateTime updatedAt;
}

/// 内存 Mock 仓库：数据结构与 `docs/api-contract.md` 附录 A 一一对应。
class MockStore {
  MockStore._({Random? random}) : _random = random ?? Random();

  static final MockStore instance = MockStore._();

  /// 契约测试专用：固定随机种子、独立实例，避免用例之间共享状态。
  factory MockStore.forTest({int seed = 0}) {
    final store = MockStore._(random: Random(seed));
    store._ensureSeeded();
    return store;
  }

  static const int sampleMinCount = 5;
  static const String modelVersion = 'mobilenet-v3-small-fp32-1024-v1';
  static const double threshold = 0.78;
  static const double diffThreshold = 0.05;
  static const int candidateLimit = 2;

  final List<_MockUser> _users = [];
  final Map<int, _MockFamily> _families = {};
  final List<_MockMembership> _memberships = [];
  final List<_MockPet> _pets = [];
  final List<_MockPhoto> _photos = [];
  final List<_MockSample> _samples = [];
  final List<_MockDiary> _diaries = [];

  final Map<String, int> _accessTokens = {};
  final Map<String, int> _refreshTokens = {};
  final Set<String> _revokedTokens = {};

  final Random _random;

  int _nextUserId = 3;
  int _nextFamilyId = 11;
  int _nextPhotoId = 9049;
  int _nextSampleId = 509;
  int _nextDiaryId = 7007;

  bool _seeded = false;

  void _ensureSeeded() {
    if (_seeded) return;
    _seeded = true;
    _seed();
  }

  /// 测试用例之间重置全部内存状态并重新播种。
  void resetForTest() {
    _users.clear();
    _families.clear();
    _memberships.clear();
    _pets.clear();
    _photos.clear();
    _samples.clear();
    _diaries.clear();
    _accessTokens.clear();
    _refreshTokens.clear();
    _revokedTokens.clear();
    _nextUserId = 3;
    _nextFamilyId = 11;
    _nextPhotoId = 9049;
    _nextSampleId = 509;
    _nextDiaryId = 7007;
    _seeded = false;
    _ensureSeeded();
  }

  /// 测试专用：停用账号（模拟管理端封禁），用于验证客户端 10004 分支。
  void disableUserForTest(int userId) {
    for (final user in _users) {
      if (user.id == userId) user.status = 0;
    }
  }

  /// 测试专用：把用户移出当前家庭（模拟被管理员移除），用于验证 20008。
  void removeMembershipForTest(int userId) {
    for (final membership in _memberships) {
      if (membership.userId == userId && !membership.isDeleted) {
        membership.isDeleted = true;
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 入口
  // ---------------------------------------------------------------------------

  MockHttpResponse handle(RequestOptions options) {
    _ensureSeeded();
    final path = options.uri.path;
    if (!path.startsWith(ApiPath.prefix)) {
      return _fail(ErrorCode.serverError);
    }
    final rest = path.substring(ApiPath.prefix.length);
    final method = options.method.toUpperCase();

    final public = rest == '/auth/register' ||
        rest == '/auth/login' ||
        rest == '/auth/refresh';

    _MockUser? user;
    if (!public) {
      user = _authUser(options);
      if (user == null) return _fail(ErrorCode.tokenInvalid);
      if (user.status == 0) return _fail(ErrorCode.accountDisabled);
      if (MockControl.consumeExpireAccessOnce()) {
        return _fail(ErrorCode.tokenInvalid);
      }
    }

    if (method == 'POST' && rest == '/auth/register') {
      return _register(options);
    }
    if (method == 'POST' && rest == '/auth/login') {
      return _login(options);
    }
    if (method == 'POST' && rest == '/auth/refresh') {
      return _refresh(options);
    }
    if (method == 'POST' && rest == '/auth/logout') {
      return _logout(options, user!);
    }
    if (method == 'GET' && rest == '/config/recognize') {
      return _ok(const RecognizeConfig(
        modelVersion: modelVersion,
        sampleMinCount: sampleMinCount,
        threshold: threshold,
        diffThreshold: diffThreshold,
        candidateLimit: candidateLimit,
      ).toJson());
    }
    if (method == 'GET' && rest == '/families/current') {
      return _familyCurrent(user!);
    }
    if (method == 'POST' && rest == '/families') {
      return _createFamily(options, user!);
    }
    if (method == 'POST' && rest == '/families/join') {
      return _joinFamily(options, user!);
    }
    if (method == 'POST' && rest == '/families/invite-code') {
      return _inviteCode(user!);
    }
    if (method == 'POST' && rest == '/families/leave') {
      return _leaveFamily(user!);
    }
    if (method == 'POST' && rest == '/families/dissolve') {
      return _dissolveFamily(options, user!);
    }

    final removeMatch = RegExp(r'^/families/members/(\d+)$').firstMatch(rest);
    if (method == 'DELETE' && removeMatch != null) {
      return _removeMember(user!, int.parse(removeMatch.group(1)!));
    }
    final transferMatch =
        RegExp(r'^/families/members/(\d+)/transfer$').firstMatch(rest);
    if (method == 'POST' && transferMatch != null) {
      return _transferAdmin(user!, int.parse(transferMatch.group(1)!));
    }

    if (method == 'GET' && rest == '/pets') {
      return _petList(user!);
    }
    if (method == 'POST' && rest == '/pets') {
      return _createPet(options, user!);
    }
    final sampleListMatch =
        RegExp(r'^/pets/(\d+)/samples$').firstMatch(rest);
    if (sampleListMatch != null) {
      final petId = int.parse(sampleListMatch.group(1)!);
      if (method == 'GET') return _sampleList(options, user!, petId);
      if (method == 'POST') return _addSample(options, user!, petId);
    }
    final photoListMatch = RegExp(r'^/pets/(\d+)/photos$').firstMatch(rest);
    if (method == 'GET' && photoListMatch != null) {
      return _photoList(options, user!, int.parse(photoListMatch.group(1)!));
    }
    final diaryListMatch = RegExp(r'^/pets/(\d+)/diaries$').firstMatch(rest);
    if (method == 'GET' && diaryListMatch != null) {
      return _diaryList(options, user!, int.parse(diaryListMatch.group(1)!));
    }
    final petMatch = RegExp(r'^/pets/(\d+)$').firstMatch(rest);
    if (petMatch != null) {
      final petId = int.parse(petMatch.group(1)!);
      if (method == 'GET') return _petDetail(user!, petId);
      if (method == 'PATCH') return _updatePet(options, user!, petId);
    }

    final sampleMatch = RegExp(r'^/samples/(\d+)$').firstMatch(rest);
    if (method == 'DELETE' && sampleMatch != null) {
      return _deleteSample(user!, int.parse(sampleMatch.group(1)!));
    }

    if (method == 'POST' && rest == '/photos') {
      return _uploadPhoto(options, user!);
    }
    final photoMatch = RegExp(r'^/photos/(\d+)$').firstMatch(rest);
    if (photoMatch != null) {
      final photoId = int.parse(photoMatch.group(1)!);
      if (method == 'GET') return _photoDetail(user!, photoId);
      if (method == 'PATCH') return _updatePhoto(options, user!, photoId);
      if (method == 'DELETE') return _deletePhoto(user!, photoId);
    }

    if (method == 'POST' && rest == '/diaries') {
      return _createDiary(options, user!);
    }
    final diaryMatch = RegExp(r'^/diaries/(\d+)$').firstMatch(rest);
    if (diaryMatch != null) {
      final diaryId = int.parse(diaryMatch.group(1)!);
      if (method == 'GET') return _diaryDetail(user!, diaryId);
      if (method == 'PATCH') return _updateDiary(options, user!, diaryId);
      if (method == 'DELETE') return _deleteDiary(user!, diaryId);
    }

    return _fail(ErrorCode.serverError);
  }

  // ---------------------------------------------------------------------------
  // 认证
  // ---------------------------------------------------------------------------

  MockHttpResponse _register(RequestOptions options) {
    final body = _jsonBody(options);
    final account = (body['account'] as String? ?? '').trim();
    final password = body['password'] as String? ?? '';
    final rawNickname = (body['nickname'] as String?)?.trim();
    final nickname = rawNickname == null || rawNickname.isEmpty
        ? null
        : rawNickname;

    final validNickname = nickname == null || nickname.length <= 32;
    if (!_validAccount(account) ||
        !_validPassword(password) ||
        !validNickname) {
      return _fail(ErrorCode.paramInvalid);
    }
    if (_users.any((u) => u.account == account)) {
      return _fail(ErrorCode.accountExists);
    }
    final user = _MockUser(
      id: _nextUserId++,
      account: account,
      password: password,
      nickname: nickname,
      status: 1,
      createdAt: _now(),
    );
    _users.add(user);
    return MockHttpResponse(201, _envelope(_issueLogin(user).toJson()));
  }

  MockHttpResponse _login(RequestOptions options) {
    final body = _jsonBody(options);
    final account = (body['account'] as String? ?? '').trim();
    final password = body['password'] as String? ?? '';
    _MockUser? user;
    for (final item in _users) {
      if (item.account == account) user = item;
    }
    if (user == null || user.password != password) {
      return _fail(ErrorCode.badCredentials);
    }
    if (user.status == 0) {
      return _fail(ErrorCode.accountDisabled);
    }
    return _ok(_issueLogin(user).toJson());
  }

  MockHttpResponse _refresh(RequestOptions options) {
    final body = _jsonBody(options);
    final token = body['refreshToken'] as String?;
    final userId =
        (token == null ? null : _refreshTokens[token]) ?? _userIdOf(token, 'mock-r');
    if (userId == null) {
      return _fail(ErrorCode.tokenInvalid);
    }
    final user = _userById(userId);
    if (user == null) return _fail(ErrorCode.tokenInvalid);
    if (user.status == 0) {
      _revokeToken(token);
      return _fail(ErrorCode.accountDisabled);
    }
    _revokeToken(token);
    final access = _newToken('mock-a', userId);
    final refresh = _newToken('mock-r', userId);
    _accessTokens[access] = userId;
    _refreshTokens[refresh] = userId;
    MockControl.recordRefresh();
    return _ok(RefreshResult(
      accessToken: access,
      refreshToken: refresh,
      tokenType: 'Bearer',
      expiresIn: 1800,
    ).toJson());
  }

  MockHttpResponse _logout(RequestOptions options, _MockUser user) {
    _revokeTokens(user.id);
    return MockHttpResponse(204, _envelope(null));
  }

  void _revokeToken(String? token) {
    if (token == null) return;
    _revokedTokens.add(token);
    _accessTokens.remove(token);
    _refreshTokens.remove(token);
  }

  void _revokeTokens(int userId) {
    final tokens = <String>[
      ..._accessTokens.entries.where((e) => e.value == userId).map((e) => e.key),
      ..._refreshTokens.entries
          .where((e) => e.value == userId)
          .map((e) => e.key),
    ];
    for (final token in tokens) {
      _revokedTokens.add(token);
    }
    _accessTokens.removeWhere((_, uid) => uid == userId);
    _refreshTokens.removeWhere((_, uid) => uid == userId);
  }

  LoginResult _issueLogin(_MockUser user) {
    final access = _newToken('mock-a', user.id);
    final refresh = _newToken('mock-r', user.id);
    _accessTokens[access] = user.id;
    _refreshTokens[refresh] = user.id;
    final membership = _activeMembership(user.id);
    FamilyBrief? brief;
    if (membership != null) {
      final family = _families[membership.familyId]!;
      if (family.status == 1) {
        brief = FamilyBrief(
          id: family.id,
          name: family.name,
          myRole: membership.role,
        );
      }
    }
    return LoginResult(
      accessToken: access,
      refreshToken: refresh,
      tokenType: 'Bearer',
      expiresIn: 1800,
      user: _userModel(user),
      family: brief,
    );
  }

  _MockUser? _authUser(RequestOptions options) {
    final header = options.headers['Authorization'] ??
        options.headers['authorization'];
    if (header is! String || !header.startsWith('Bearer ')) return null;
    final raw = header.substring(7);
    final userId = _accessTokens[raw] ?? _userIdOf(raw, 'mock-a');
    if (userId == null) return null;
    // 从字符串恢复身份的令牌登记进映射，后续登出/停用才能吊销它。
    _accessTokens[raw] = userId;
    return _userById(userId);
  }

  /// Mock 专用自描述令牌：`mock-a.<userId>.<random>` / `mock-r.<userId>.<random>`。
  /// 进程重启后内存映射为空，仍可从字符串恢复身份，用于验证“重启保持登录”。
  String _newToken(String kind, int userId) {
    const chars = '0123456789abcdef';
    final suffix =
        List.generate(32, (_) => chars[_random.nextInt(chars.length)]).join();
    return '$kind.$userId.$suffix';
  }

  int? _userIdOf(String? token, String kind) {
    if (token == null || token.isEmpty) return null;
    if (_revokedTokens.contains(token)) return null;
    final parts = token.split('.');
    if (parts.length != 3 || parts[0] != kind) return null;
    final id = int.tryParse(parts[1]);
    if (id == null) return null;
    return _userById(id) == null ? null : id;
  }

  // ---------------------------------------------------------------------------
  // 家庭
  // ---------------------------------------------------------------------------

  MockHttpResponse _familyCurrent(_MockUser user) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final members = <Member>[];
    for (final item in _memberships) {
      if (item.familyId != family.id || item.isDeleted) continue;
      final memberUser = _userById(item.userId);
      if (memberUser == null) continue;
      members.add(Member(
        userId: memberUser.id,
        account: memberUser.account,
        displayName: _displayName(memberUser),
        role: item.role,
        joinedAt: item.joinedAt,
        isMe: memberUser.id == user.id,
      ));
    }
    members.sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
    return _ok(FamilyCurrent(
      family: _familyModel(family),
      myRole: membership.role,
      myUserId: user.id,
      members: members,
    ).toJson());
  }

  MockHttpResponse _createFamily(RequestOptions options, _MockUser user) {
    if (_activeMembership(user.id) != null) {
      return _fail(ErrorCode.familyExists);
    }
    final name = (_jsonBody(options)['name'] as String? ?? '').trim();
    if (name.isEmpty || name.length > 64) {
      return _fail(ErrorCode.paramInvalid);
    }
    final family = _MockFamily(
      id: _nextFamilyId++,
      name: name,
      status: 1,
      inviteCode: _newInviteCode(),
      inviteExpiresAt: _now().add(const Duration(days: 7)),
      inviteRemainingUses: 5,
      createdAt: _now(),
    );
    _families[family.id] = family;
    _memberships.add(_MockMembership(
      familyId: family.id,
      userId: user.id,
      role: 'ADMIN',
      joinedAt: _now(),
    ));
    final data = _familyModel(family).toJson()
      ..['myRole'] = 'ADMIN';
    return MockHttpResponse(201, _envelope(data));
  }

  MockHttpResponse _joinFamily(RequestOptions options, _MockUser user) {
    if (_activeMembership(user.id) != null) {
      return _fail(ErrorCode.familyExists);
    }
    final code = (_jsonBody(options)['inviteCode'] as String? ?? '').trim();
    _MockFamily? family;
    for (final item in _families.values) {
      if (item.inviteCode == code &&
          item.status == 1 &&
          item.inviteRemainingUses > 0 &&
          item.inviteExpiresAt.isAfter(_now())) {
        family = item;
        break;
      }
    }
    if (family == null) return _fail(ErrorCode.inviteInvalid);
    family.inviteRemainingUses -= 1;
    final membership = _MockMembership(
      familyId: family.id,
      userId: user.id,
      role: 'MEMBER',
      joinedAt: _now(),
    );
    _memberships.add(membership);
    return _ok(JoinFamilyResult(
      family: _familyModel(family),
      myRole: membership.role,
      myUserId: user.id,
    ).toJson());
  }

  MockHttpResponse _inviteCode(_MockUser user) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (membership.role != 'ADMIN') return _fail(ErrorCode.forbidden);
    family.inviteCode = _newInviteCode();
    family.inviteExpiresAt = _now().add(const Duration(days: 7));
    family.inviteRemainingUses = 5;
    return _ok(InviteCode(
      inviteCode: family.inviteCode,
      expiresAt: family.inviteExpiresAt,
      remainingUses: family.inviteRemainingUses,
    ).toJson());
  }

  MockHttpResponse _removeMember(_MockUser user, int targetId) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (membership.role != 'ADMIN') return _fail(ErrorCode.forbidden);
    final target = _activeMembership(targetId);
    if (target == null || target.familyId != family.id) {
      return _fail(ErrorCode.memberNotFound);
    }
    if (target.userId == user.id) return _fail(ErrorCode.lastAdmin);
    if (target.role == 'ADMIN' && _adminCount(family.id) <= 1) {
      return _fail(ErrorCode.lastAdmin);
    }
    target.isDeleted = true;
    // 家庭级变更不吊销令牌（契约 V1.3 §3.5）：目标后续请求因成员关系缺失返回 20008。
    return MockHttpResponse(204, _envelope(null));
  }

  MockHttpResponse _transferAdmin(_MockUser user, int targetId) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (membership.role != 'ADMIN') return _fail(ErrorCode.forbidden);
    final target = _activeMembership(targetId);
    if (target == null || target.familyId != family.id) {
      return _fail(ErrorCode.memberNotFound);
    }
    if (target.role == 'ADMIN') return _fail(ErrorCode.memberAlreadyAdmin);
    target.role = 'ADMIN';
    membership.role = 'MEMBER';
    // 家庭级变更不吊销令牌（契约 V1.3 §3.6）：双方保持登录，角色以成员关系为准。
    return _ok(
      const TransferResult(oldRole: 'MEMBER', newRole: 'ADMIN').toJson(),
    );
  }

  MockHttpResponse _leaveFamily(_MockUser user) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (membership.role == 'ADMIN' && _adminCount(family.id) <= 1) {
      return _fail(ErrorCode.lastAdmin);
    }
    membership.isDeleted = true;
    // 家庭级变更不吊销令牌（契约 V1.3 §3.7）：本人保持登录，后续请求返回 20008。
    return MockHttpResponse(204, _envelope(null));
  }

  MockHttpResponse _dissolveFamily(RequestOptions options, _MockUser user) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (membership.role != 'ADMIN') return _fail(ErrorCode.forbidden);
    final confirmName =
        (_jsonBody(options)['confirmName'] as String? ?? '').trim();
    if (confirmName != family.name) {
      return _fail(ErrorCode.familyNameMismatch);
    }
    family.status = 0;
    family.dissolvedAt = _now();
    // 家庭级变更不吊销令牌（契约 V1.3 §3.8）：成员后续请求返回 20007，客户端跳 /family/setup。
    return MockHttpResponse(204, _envelope(null));
  }

  // ---------------------------------------------------------------------------
  // 宠物
  // ---------------------------------------------------------------------------

  MockHttpResponse _petList(_MockUser user) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final pets = _pets.where((p) => _petFamilyId(p.id) == family.id).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return _ok(pets.map((p) => _petModel(p).toJson()).toList());
  }

  MockHttpResponse _createPet(RequestOptions options, _MockUser user) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final body = _jsonBody(options);
    final name = (body['name'] as String? ?? '').trim();
    final type = (body['type'] as String? ?? '').trim();
    final breed = (body['breed'] as String?)?.trim();
    final note = (body['note'] as String?)?.trim();
    if (name.isEmpty ||
        name.length > 32 ||
        type.isEmpty ||
        type.length > 32 ||
        (breed != null && breed.length > 64) ||
        (note != null && note.length > 500)) {
      return _fail(ErrorCode.paramInvalid);
    }
    final birthRaw = (body['birthDate'] as String?)?.trim();
    DateTime? birthDate;
    if (birthRaw != null && birthRaw.isNotEmpty) {
      birthDate = _tryParseDate(birthRaw);
      if (birthDate == null) return _fail(ErrorCode.paramInvalid);
    }
    final pet = _MockPet(
      id: _pets.isEmpty ? 101 : _pets.last.id + 1,
      familyId: family.id,
      name: name,
      type: type,
      breed: (breed == null || breed.isEmpty) ? null : breed,
      birthDate: birthDate,
      note: (note == null || note.isEmpty) ? null : note,
      createdAt: _now(),
      createdBy: user.id,
    );
    _pets.add(pet);
    return MockHttpResponse(201, _envelope(_petModel(pet).toJson()));
  }

  MockHttpResponse _petDetail(_MockUser user, int petId) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final pet = _petById(petId);
    if (pet == null || _petFamilyId(petId) != family.id) {
      return _fail(ErrorCode.petNotFound);
    }
    return _ok(_petModel(pet).toJson());
  }

  MockHttpResponse _updatePet(
    RequestOptions options,
    _MockUser user,
    int petId,
  ) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (membership.role != 'ADMIN') return _fail(ErrorCode.forbidden);
    final pet = _petById(petId);
    if (pet == null || _petFamilyId(petId) != family.id) {
      return _fail(ErrorCode.petNotFound);
    }
    final body = _jsonBody(options);
    if (body.containsKey('name')) {
      final name = (body['name'] as String? ?? '').trim();
      if (name.isEmpty || name.length > 32) {
        return _fail(ErrorCode.paramInvalid);
      }
      pet.name = name;
    }
    if (body.containsKey('type')) {
      final type = (body['type'] as String? ?? '').trim();
      if (type.isEmpty || type.length > 32) {
        return _fail(ErrorCode.paramInvalid);
      }
      pet.type = type;
    }
    if (body.containsKey('breed')) {
      final breed = (body['breed'] as String?)?.trim();
      if (breed != null && breed.length > 64) {
        return _fail(ErrorCode.paramInvalid);
      }
      pet.breed = (breed == null || breed.isEmpty) ? null : breed;
    }
    if (body.containsKey('note')) {
      final note = (body['note'] as String?)?.trim();
      if (note != null && note.length > 500) {
        return _fail(ErrorCode.paramInvalid);
      }
      pet.note = (note == null || note.isEmpty) ? null : note;
    }
    if (body.containsKey('birthDate')) {
      final raw = (body['birthDate'] as String?)?.trim();
      if (raw == null || raw.isEmpty) {
        pet.birthDate = null;
      } else {
        final parsed = _tryParseDate(raw);
        if (parsed == null) return _fail(ErrorCode.paramInvalid);
        pet.birthDate = parsed;
      }
    }
    return _ok(_petModel(pet).toJson());
  }

  // ---------------------------------------------------------------------------
  // 参考样本
  // ---------------------------------------------------------------------------

  MockHttpResponse _sampleList(
    RequestOptions options,
    _MockUser user,
    int petId,
  ) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (_petFamilyId(petId) != family.id) return _fail(ErrorCode.petNotFound);
    final sortIssue = _validateSort(
      options,
      const {'createdAt', 'id'},
    );
    if (sortIssue != null) return sortIssue;
    final sortSpec = _sortSpec(options, 'createdAt');
    final samples = _samples.where((s) => s.petId == petId).toList()
      ..sort((a, b) {
        final cmp = sortSpec.field == 'id'
            ? a.id.compareTo(b.id)
            : a.createdAt.compareTo(b.createdAt);
        final primary = sortSpec.desc ? -cmp : cmp;
        if (primary != 0) return primary;
        return sortSpec.desc ? b.id.compareTo(a.id) : a.id.compareTo(b.id);
      });
    final paging = _paging(options);
    final start = (paging.page - 1) * paging.size;
    final items = start >= samples.length
        ? <PetSample>[]
        : samples
            .skip(start)
            .take(paging.size)
            .map(_sampleModel)
            .toList();
    return _ok(SamplePage(
      list: items,
      total: samples.length,
      page: paging.page,
      size: paging.size,
      sampleMinCount: sampleMinCount,
      modelVersion: modelVersion,
    ).toJson());
  }

  MockHttpResponse _addSample(
    RequestOptions options,
    _MockUser user,
    int petId,
  ) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (_petFamilyId(petId) != family.id) return _fail(ErrorCode.petNotFound);
    final raw = _jsonBody(options)['photoId'];
    final photoId = raw is num ? raw.toInt() : int.tryParse('$raw');
    if (photoId == null) return _fail(ErrorCode.paramInvalid);
    final photo = _photoById(photoId);
    if (photo == null || _petFamilyId(photo.petId) != family.id) {
      return _fail(ErrorCode.photoNotFound);
    }
    if (photo.petId != petId) return _fail(ErrorCode.paramInvalid);
    if (_samples.any((s) => s.petId == petId && s.photoId == photoId)) {
      return _fail(ErrorCode.sampleExists);
    }
    final sample = _MockSample(
      id: _nextSampleId++,
      petId: petId,
      photoId: photoId,
      createdAt: _now(),
      createdBy: user.id,
    );
    _samples.add(sample);
    return MockHttpResponse(201, _envelope(_sampleModel(sample).toJson()));
  }

  MockHttpResponse _deleteSample(_MockUser user, int sampleId) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    _MockSample? sample;
    for (final item in _samples) {
      if (item.id == sampleId) sample = item;
    }
    // 契约 V1.3：不可见/不存在（含跨家庭）一律幂等 204，不删除、不报错。
    if (sample == null) return MockHttpResponse(204, _envelope(null));
    if (_petFamilyId(sample.petId) != family.id) {
      return MockHttpResponse(204, _envelope(null));
    }
    if (membership.role != 'ADMIN' && sample.createdBy != user.id) {
      return _fail(ErrorCode.forbidden);
    }
    _samples.remove(sample);
    return MockHttpResponse(204, _envelope(null));
  }

  // ---------------------------------------------------------------------------
  // 照片
  // ---------------------------------------------------------------------------

  MockHttpResponse _photoList(
    RequestOptions options,
    _MockUser user,
    int petId,
  ) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (_petFamilyId(petId) != family.id) return _fail(ErrorCode.petNotFound);
    final sortIssue = _validateSort(
      options,
      const {'shotDate', 'createdAt', 'id'},
    );
    if (sortIssue != null) return sortIssue;
    final sortSpec = _sortSpec(options, 'shotDate');
    final photos = _photos.where((p) => p.petId == petId).toList()
      ..sort((a, b) {
        final cmp = switch (sortSpec.field) {
          'createdAt' => a.createdAt.compareTo(b.createdAt),
          'id' => a.id.compareTo(b.id),
          _ => a.shotDate.compareTo(b.shotDate),
        };
        final primary = sortSpec.desc ? -cmp : cmp;
        if (primary != 0) return primary;
        return sortSpec.desc ? b.id.compareTo(a.id) : a.id.compareTo(b.id);
      });
    final paging = _paging(options);
    final start = (paging.page - 1) * paging.size;
    final items = start >= photos.length
        ? <Photo>[]
        : photos.skip(start).take(paging.size).map(_photoModel).toList();
    return _ok(PhotoPage(
      list: items,
      total: photos.length,
      page: paging.page,
      size: paging.size,
    ).toJson());
  }

  MockHttpResponse _uploadPhoto(RequestOptions options, _MockUser user) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final data = options.data;
    if (data is! FormData) return _fail(ErrorCode.uploadRejected);
    final clientRequestId = _formField(data, 'clientRequestId');
    if (clientRequestId == null ||
        clientRequestId.isEmpty ||
        clientRequestId.length > 64) {
      return _fail(ErrorCode.paramInvalid);
    }
    for (final photo in _photos) {
      if (photo.clientRequestId == clientRequestId &&
          _petFamilyId(photo.petId) == family.id) {
        return _ok(_photoModel(photo).toJson());
      }
    }
    final petIdRaw = _formField(data, 'petId');
    final petId = int.tryParse(petIdRaw ?? '');
    if (petId == null || _petFamilyId(petId) != family.id) {
      return _fail(ErrorCode.paramInvalid);
    }
    final shotRaw = _formField(data, 'shotDate');
    final shotDate = shotRaw == null ? null : _tryParseDate(shotRaw);
    if (shotDate == null) return _fail(ErrorCode.paramInvalid);
    final description = _formField(data, 'description');
    if (description != null && description.length > 300) {
      return _fail(ErrorCode.paramInvalid);
    }
    final file = data.files.isEmpty ? null : data.files.first.value;
    if (file == null) return _fail(ErrorCode.uploadRejected);
    // 契约 §6.2 的 10 MB / 格式限制在此按大小与扩展名模拟，真实解码由后端负责。
    if (file.length > 10 * 1024 * 1024) {
      return _fail(ErrorCode.uploadRejected);
    }
    final filename = file.filename ?? '';
    final ext = filename.contains('.')
        ? filename.split('.').last.toLowerCase()
        : '';
    if (!const <String>{'jpg', 'jpeg', 'png', 'heic'}.contains(ext)) {
      return _fail(ErrorCode.uploadRejected);
    }
    // 随机失败（契约 §11：10% 概率 50201）放在参数校验之后，
    // 非法请求不会被 50201 掩盖；调试面板的一次性开关优先于随机。
    if (MockControl.consumeFailNextUpload() || _random.nextDouble() < 0.1) {
      return _fail(ErrorCode.uploadRejected);
    }
    final id = _nextPhotoId++;
    final assetIndex = (id - 9001) % 3 + 1;
    final photo = _MockPhoto(
      id: id,
      petId: petId,
      url: 'assets/mock/photo_$assetIndex.png',
      thumbUrl: 'assets/mock/photo_$assetIndex.png',
      shotDate: shotDate,
      description: (description == null || description.isEmpty)
          ? null
          : description,
      sizeBytes: file.length,
      createdBy: user.id,
      createdAt: _now(),
      clientRequestId: clientRequestId,
    );
    _photos.add(photo);
    return MockHttpResponse(201, _envelope(_photoModel(photo).toJson()));
  }

  MockHttpResponse _photoDetail(_MockUser user, int photoId) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final photo = _photoById(photoId);
    if (photo == null || _petFamilyId(photo.petId) != family.id) {
      return _fail(ErrorCode.photoNotFound);
    }
    return _ok(_photoModel(photo).toJson());
  }

  MockHttpResponse _updatePhoto(
    RequestOptions options,
    _MockUser user,
    int photoId,
  ) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final photo = _photoById(photoId);
    if (photo == null || _petFamilyId(photo.petId) != family.id) {
      return _fail(ErrorCode.photoNotFound);
    }
    if (membership.role != 'ADMIN' && photo.createdBy != user.id) {
      return _fail(ErrorCode.forbidden);
    }
    final body = _jsonBody(options);
    if (body.containsKey('petId')) {
      final raw = body['petId'];
      final targetPetId = raw is num ? raw.toInt() : int.tryParse('$raw');
      if (targetPetId == null || _petFamilyId(targetPetId) != family.id) {
        return _fail(ErrorCode.petNotFound);
      }
      if (targetPetId != photo.petId) {
        if (_samples.any((s) => s.photoId == photo.id)) {
          return _fail(ErrorCode.photoLinkedSample);
        }
        photo.petId = targetPetId;
      }
    }
    if (body.containsKey('shotDate')) {
      final raw = (body['shotDate'] as String?)?.trim();
      final parsed = raw == null ? null : _tryParseDate(raw);
      if (parsed == null) return _fail(ErrorCode.paramInvalid);
      photo.shotDate = parsed;
    }
    if (body.containsKey('description')) {
      final description = (body['description'] as String?)?.trim();
      if (description != null && description.length > 300) {
        return _fail(ErrorCode.paramInvalid);
      }
      photo.description =
          (description == null || description.isEmpty) ? null : description;
    }
    return _ok(_photoModel(photo).toJson());
  }

  MockHttpResponse _deletePhoto(_MockUser user, int photoId) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final photo = _photoById(photoId);
    if (photo == null || _petFamilyId(photo.petId) != family.id) {
      return _fail(ErrorCode.photoNotFound);
    }
    if (membership.role != 'ADMIN' && photo.createdBy != user.id) {
      return _fail(ErrorCode.forbidden);
    }
    if (_samples.any((s) => s.photoId == photo.id)) {
      return _fail(ErrorCode.photoLinkedSample);
    }
    _photos.remove(photo);
    return MockHttpResponse(204, _envelope(null));
  }

  // ---------------------------------------------------------------------------
  // 日记
  // ---------------------------------------------------------------------------

  MockHttpResponse _diaryList(
    RequestOptions options,
    _MockUser user,
    int petId,
  ) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    if (_petFamilyId(petId) != family.id) return _fail(ErrorCode.petNotFound);
    final sortIssue = _validateSort(
      options,
      const {'createdAt', 'updatedAt', 'id'},
    );
    if (sortIssue != null) return sortIssue;
    final sortSpec = _sortSpec(options, 'createdAt');
    final diaries = _diaries.where((d) => d.petId == petId).toList()
      ..sort((a, b) {
        final cmp = switch (sortSpec.field) {
          'updatedAt' => a.updatedAt.compareTo(b.updatedAt),
          'id' => a.id.compareTo(b.id),
          _ => a.createdAt.compareTo(b.createdAt),
        };
        final primary = sortSpec.desc ? -cmp : cmp;
        if (primary != 0) return primary;
        return sortSpec.desc ? b.id.compareTo(a.id) : a.id.compareTo(b.id);
      });
    final paging = _paging(options);
    final start = (paging.page - 1) * paging.size;
    final items = start >= diaries.length
        ? <Diary>[]
        : diaries.skip(start).take(paging.size).map(_diaryModel).toList();
    return _ok(DiaryPage(
      list: items,
      total: diaries.length,
      page: paging.page,
      size: paging.size,
    ).toJson());
  }

  MockHttpResponse _createDiary(RequestOptions options, _MockUser user) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final body = _jsonBody(options);
    final petIdRaw = body['petId'];
    final petId = petIdRaw is num ? petIdRaw.toInt() : int.tryParse('$petIdRaw');
    final content = (body['content'] as String? ?? '').trim();
    if (petId == null || _petFamilyId(petId) != family.id) {
      return _fail(ErrorCode.petNotFound);
    }
    if (content.isEmpty || content.length > 2000) {
      return _fail(ErrorCode.paramInvalid);
    }
    final diary = _MockDiary(
      id: _nextDiaryId++,
      petId: petId,
      content: content,
      createdBy: user.id,
      createdAt: _now(),
      updatedAt: _now(),
    );
    _diaries.add(diary);
    return MockHttpResponse(201, _envelope(_diaryModel(diary).toJson()));
  }

  MockHttpResponse _diaryDetail(_MockUser user, int diaryId) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final diary = _diaryById(diaryId);
    if (diary == null || _petFamilyId(diary.petId) != family.id) {
      return _fail(ErrorCode.diaryNotFound);
    }
    return _ok(_diaryModel(diary).toJson());
  }

  MockHttpResponse _updateDiary(
    RequestOptions options,
    _MockUser user,
    int diaryId,
  ) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final diary = _diaryById(diaryId);
    if (diary == null || _petFamilyId(diary.petId) != family.id) {
      return _fail(ErrorCode.diaryNotFound);
    }
    if (membership.role != 'ADMIN' && diary.createdBy != user.id) {
      return _fail(ErrorCode.forbidden);
    }
    final content = (_jsonBody(options)['content'] as String? ?? '').trim();
    if (content.isEmpty || content.length > 2000) {
      return _fail(ErrorCode.paramInvalid);
    }
    diary.content = content;
    diary.updatedAt = _now();
    return _ok(_diaryModel(diary).toJson());
  }

  MockHttpResponse _deleteDiary(_MockUser user, int diaryId) {
    final membership = _activeMembership(user.id);
    if (membership == null) return _fail(ErrorCode.noFamily);
    final family = _families[membership.familyId]!;
    if (family.status != 1) return _fail(ErrorCode.familyDissolved);
    final diary = _diaryById(diaryId);
    if (diary == null || _petFamilyId(diary.petId) != family.id) {
      return _fail(ErrorCode.diaryNotFound);
    }
    if (membership.role != 'ADMIN' && diary.createdBy != user.id) {
      return _fail(ErrorCode.forbidden);
    }
    _diaries.remove(diary);
    return MockHttpResponse(204, _envelope(null));
  }

  // ---------------------------------------------------------------------------
  // 模型映射
  // ---------------------------------------------------------------------------

  User _userModel(_MockUser u) => User(
        id: u.id,
        account: u.account,
        nickname: u.nickname,
        status: u.status,
        createdAt: u.createdAt,
      );

  Family _familyModel(_MockFamily f) => Family(
        id: f.id,
        name: f.name,
        status: f.status,
        inviteExpiresAt: f.inviteExpiresAt,
        inviteRemainingUses: f.inviteRemainingUses,
        dissolvedAt: f.dissolvedAt,
        createdAt: f.createdAt,
      );

  Pet _petModel(_MockPet pet) {
    final count = _samples.where((s) => s.petId == pet.id).length;
    return Pet(
      id: pet.id,
      name: pet.name,
      type: pet.type,
      avatarUrl: null,
      breed: pet.breed,
      birthDate: pet.birthDate,
      note: pet.note,
      sampleCount: count,
      recognizable: count >= sampleMinCount,
      createdAt: pet.createdAt,
      createdBy: pet.createdBy,
      createdByName: _createdByName(pet.createdBy),
    );
  }

  PetSample _sampleModel(_MockSample sample) {
    final photo = _photoById(sample.photoId)!;
    return PetSample(
      id: sample.id,
      petId: sample.petId,
      photoId: sample.photoId,
      url: photo.url,
      thumbUrl: photo.thumbUrl,
      createdAt: sample.createdAt,
      createdBy: sample.createdBy,
      createdByName: _createdByName(sample.createdBy) ?? '已移出成员',
    );
  }

  Photo _photoModel(_MockPhoto photo) {
    final pet = _petById(photo.petId);
    final creatorActive = _activeMembership(photo.createdBy) != null;
    return Photo(
      id: photo.id,
      petId: photo.petId,
      petName: pet?.name,
      url: photo.url,
      thumbUrl: photo.thumbUrl,
      shotDate: photo.shotDate,
      description: photo.description,
      mimeType: 'image/jpeg',
      sizeBytes: photo.sizeBytes,
      width: photo.width,
      height: photo.height,
      isSample: _samples.any((s) => s.photoId == photo.id),
      createdBy: photo.createdBy,
      createdByName: _createdByName(photo.createdBy) ?? '已移出成员',
      createdByActive: creatorActive,
      createdAt: photo.createdAt,
    );
  }

  Diary _diaryModel(_MockDiary diary) => Diary(
        id: diary.id,
        petId: diary.petId,
        content: diary.content,
        truncated: null,
        createdBy: diary.createdBy,
        createdByName: _createdByName(diary.createdBy) ?? '已移出成员',
        createdByActive: _activeMembership(diary.createdBy) != null,
        createdAt: diary.createdAt,
        updatedAt: diary.updatedAt,
      );

  // ---------------------------------------------------------------------------
  // 查询辅助
  // ---------------------------------------------------------------------------

  _MockUser? _userById(int id) {
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  _MockMembership? _activeMembership(int userId) {
    for (final item in _memberships) {
      if (item.userId == userId && !item.isDeleted) return item;
    }
    return null;
  }

  _MockPet? _petById(int id) {
    for (final pet in _pets) {
      if (pet.id == id) return pet;
    }
    return null;
  }

  _MockPhoto? _photoById(int id) {
    for (final photo in _photos) {
      if (photo.id == id) return photo;
    }
    return null;
  }

  _MockDiary? _diaryById(int id) {
    for (final diary in _diaries) {
      if (diary.id == id) return diary;
    }
    return null;
  }

  int? _petFamilyId(int petId) => _petById(petId)?.familyId;

  int _adminCount(int familyId) {
    var count = 0;
    for (final item in _memberships) {
      if (item.familyId == familyId &&
          !item.isDeleted &&
          item.role == 'ADMIN') {
        count++;
      }
    }
    return count;
  }

  String? _createdByName(int userId) {
    final user = _userById(userId);
    if (user == null) return null;
    if (_activeMembership(userId) == null) return null;
    return _displayName(user);
  }

  String _displayName(_MockUser user) {
    final nickname = user.nickname;
    if (nickname != null && nickname.isNotEmpty) return nickname;
    final account = user.account;
    if (account.contains('@')) {
      final parts = account.split('@');
      final local = parts.first;
      final masked = local.length <= 1 ? '*' : '${local[0]}***';
      return '$masked@${parts.last}';
    }
    if (account.length >= 7) {
      return '${account.substring(0, 3)}****${account.substring(account.length - 4)}';
    }
    return account;
  }

  // ---------------------------------------------------------------------------
  // 响应辅助
  // ---------------------------------------------------------------------------

  MockHttpResponse _ok(dynamic data) =>
      MockHttpResponse(200, _envelope(data));

  Map<String, dynamic> _envelope(dynamic data) => <String, dynamic>{
        'code': 0,
        'message': 'ok',
        if (data != null) 'data': data,
        'traceId': _traceId(),
      };

  MockHttpResponse _fail(int code) {
    final body = <String, dynamic>{
      'code': code,
      'message': ErrorCode.messageFor(code),
      'traceId': _traceId(),
    };
    return MockHttpResponse(_statusFor(code), body);
  }

  int _statusFor(int code) {
    switch (code) {
      case ErrorCode.paramInvalid:
        return 400;
      case ErrorCode.badCredentials:
      case ErrorCode.tokenInvalid:
        return 401;
      case ErrorCode.accountDisabled:
      case ErrorCode.familyDissolved:
      case ErrorCode.forbidden:
        return 403;
      case ErrorCode.accountExists:
      case ErrorCode.familyExists:
      case ErrorCode.lastAdmin:
      case ErrorCode.memberAlreadyAdmin:
      case ErrorCode.sampleExists:
      case ErrorCode.photoLinkedSample:
        return 409;
      case ErrorCode.inviteInvalid:
      case ErrorCode.familyNameMismatch:
      case ErrorCode.sampleNotEnough:
      case ErrorCode.uploadRejected:
        return 422;
      case ErrorCode.memberNotFound:
      case ErrorCode.noFamily:
      case ErrorCode.petNotFound:
      case ErrorCode.photoNotFound:
      case ErrorCode.diaryNotFound:
        return 404;
      default:
        return 500;
    }
  }

  String _traceId() {
    const chars = '0123456789abcdef';
    return List.generate(32, (_) => chars[_random.nextInt(chars.length)])
        .join();
  }

  Map<String, dynamic> _jsonBody(RequestOptions options) {
    final data = options.data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const {};
  }

  String? _formField(FormData form, String key) {
    for (final entry in form.fields) {
      if (entry.key == key) return entry.value;
    }
    return null;
  }

  int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  ({int page, int size}) _paging(RequestOptions options) {
    final rawPage = _asInt(options.queryParameters['page']);
    final rawSize = _asInt(options.queryParameters['size']);
    var page = rawPage ?? 1;
    if (page < 1) page = 1;
    var size = rawSize ?? 20;
    size = size.clamp(1, 100);
    return (page: page, size: size);
  }

  MockHttpResponse? _validateSort(
    RequestOptions options,
    Set<String> allowedFields,
  ) {
    final sort = options.queryParameters['sort']?.toString();
    if (sort == null || sort.isEmpty) return null;
    final parts = sort.split(',');
    if (parts.isEmpty || !allowedFields.contains(parts.first)) {
      return _fail(ErrorCode.paramInvalid);
    }
    if (parts.length > 1 && parts[1] != 'asc' && parts[1] != 'desc') {
      return _fail(ErrorCode.paramInvalid);
    }
    return null;
  }

  ({String field, bool desc}) _sortSpec(
    RequestOptions options,
    String fallbackField,
  ) {
    final sort = options.queryParameters['sort']?.toString();
    if (sort == null || sort.isEmpty) {
      return (field: fallbackField, desc: true);
    }
    final parts = sort.split(',');
    return (
      field: parts.first,
      desc: parts.length < 2 || parts[1] != 'asc',
    );
  }

  DateTime _now() => DateTime.now();

  DateTime? _tryParseDate(String raw) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(raw);
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final value = DateTime(year, month, day);
    if (value.year != year || value.month != month || value.day != day) {
      return null;
    }
    return value;
  }

  bool _validAccount(String account) {
    if (account.length < 4 || account.length > 64) return false;
    final phone = RegExp(r'^1\d{10}$');
    final email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return phone.hasMatch(account) || email.hasMatch(account);
  }

  bool _validPassword(String password) {
    if (password.length < 8 || password.length > 32) return false;
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    return hasLetter && hasDigit;
  }

  String _newInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(6, (_) => chars[_random.nextInt(chars.length)])
        .join();
  }

  // ---------------------------------------------------------------------------
  // 预置数据
  // ---------------------------------------------------------------------------

  void _seed() {
    _users.addAll([
      _MockUser(
        id: 1,
        account: '13800001111',
        password: 'abc12345',
        nickname: '小林',
        status: 1,
        createdAt: DateTime(2026, 11, 1, 9),
      ),
      _MockUser(
        id: 2,
        account: '13900002222',
        password: 'abc12345',
        nickname: '阿May',
        status: 1,
        createdAt: DateTime(2026, 11, 3, 20),
      ),
    ]);

    _families[10] = _MockFamily(
      id: 10,
      name: '小院一家',
      status: 1,
      inviteCode: 'K3M9QX',
      inviteExpiresAt: DateTime(2026, 12, 8),
      inviteRemainingUses: 5,
      createdAt: DateTime(2026, 11, 1, 9),
    );
    _memberships.addAll([
      _MockMembership(
        familyId: 10,
        userId: 1,
        role: 'ADMIN',
        joinedAt: DateTime(2026, 11, 1, 9),
      ),
      _MockMembership(
        familyId: 10,
        userId: 2,
        role: 'MEMBER',
        joinedAt: DateTime(2026, 11, 3, 20, 11),
      ),
    ]);

    _pets.addAll([
      _MockPet(
        id: 101,
        familyId: 10,
        name: '咪咪',
        type: '猫',
        breed: '英短',
        birthDate: DateTime(2023, 5, 1),
        note: null,
        createdAt: DateTime(2026, 11, 2, 10),
        createdBy: 1,
      ),
      _MockPet(
        id: 102,
        familyId: 10,
        name: '旺财',
        type: '狗',
        breed: '柯基',
        birthDate: DateTime(2022, 10, 10),
        note: '怕打雷',
        createdAt: DateTime(2026, 11, 2, 10, 5),
        createdBy: 1,
      ),
    ]);

    const novemberDays = [
      28, 27, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 12, 10, 9, 8, 7,
      5, 3, 2, 1, 30, 29, 26,
    ];
    const octoberDays = [31, 30, 28, 27, 25, 24, 22, 20, 18, 15, 12, 8, 3];
    const septemberDays = [28, 25, 20, 15, 8, 1];

    var id = 9001;
    void addMonth(int year, int month, List<int> days) {
      for (final day in days) {
        const petId = 101;
        final shotDate = DateTime(year, month, day);
        final assetIndex = (id - 9001) % 3 + 1;
        _photos.add(_MockPhoto(
          id: id,
          petId: petId,
          url: 'assets/mock/photo_$assetIndex.png',
          thumbUrl: 'assets/mock/photo_$assetIndex.png',
          shotDate: shotDate,
          description: id % 4 == 0 ? '第 ${id - 9000} 张成长记录' : null,
          sizeBytes: 1200000 + (id - 9001) * 13731,
          width: 2048,
          height: 1536,
          createdBy: id % 5 == 0 ? 2 : 1,
          createdAt: DateTime(year, month, day, 18, 22, 10)
              .add(Duration(minutes: (id - 9001) % 50)),
        ));
        id++;
      }
    }

    addMonth(2026, 11, novemberDays);
    addMonth(2026, 10, octoberDays);
    addMonth(2026, 9, septemberDays);

    // 宠物 B 的 3 张照片（供 FIG.18 样本不足场景使用）
    for (final day in const [23, 22, 21]) {
      final shotDate = DateTime(2026, 11, day);
      _photos.add(_MockPhoto(
        id: id,
        petId: 102,
        url: 'assets/mock/photo_${(id - 9001) % 3 + 1}.png',
        thumbUrl: 'assets/mock/photo_${(id - 9001) % 3 + 1}.png',
        shotDate: shotDate,
        description: null,
        sizeBytes: 1100000 + (id - 9001) * 9371,
        width: 2048,
        height: 1536,
        createdBy: 1,
        createdAt: DateTime(2026, 11, day, 19, 5),
      ));
      id++;
    }

    final pet101Photos = _photos.where((p) => p.petId == 101).take(5).toList();
    final pet102Photos = _photos.where((p) => p.petId == 102).take(3).toList();
    var sampleId = 501;
    for (final photo in pet101Photos) {
      _samples.add(_MockSample(
        id: sampleId++,
        petId: 101,
        photoId: photo.id,
        createdAt: photo.createdAt,
        createdBy: photo.createdBy,
      ));
    }
    for (final photo in pet102Photos) {
      _samples.add(_MockSample(
        id: sampleId++,
        petId: 102,
        photoId: photo.id,
        createdAt: photo.createdAt,
        createdBy: photo.createdBy,
      ));
    }

    const diaryContents = [
      '咪咪今天第一次主动跳上窗台晒太阳，尾巴晃了一下午。',
      '旺财打雷的时候躲到沙发底下，抱出来还在发抖，晚上加了一顿罐头。',
      '带咪咪去打第三针疫苗，很乖，回家路上在航空箱里睡着了。',
      '旺财学会了新指令「握手」，练了十分钟就记住了，奖励小饼干。',
      '咪咪最近掉毛有点多，换季了，把猫窝洗了晒了一整天。',
      '两只一起抢猫抓板，最后还是咪咪赢了，旺财趴在旁边看。',
    ];
    final diaryPets = [101, 102, 101, 102, 101, 101];
    for (var i = 0; i < diaryContents.length; i++) {
      final createdAt = DateTime(2026, 11, 5 + i * 4, 20, 30);
      _diaries.add(_MockDiary(
        id: 7001 + i,
        petId: diaryPets[i],
        content: diaryContents[i],
        createdBy: i.isEven ? 1 : 2,
        createdAt: createdAt,
        updatedAt: i == 2 ? createdAt.add(const Duration(days: 1)) : createdAt,
      ));
    }

    _nextPhotoId = _photos.fold<int>(9000, (max, p) => p.id > max ? p.id : max) + 1;
    _nextSampleId =
        _samples.fold<int>(500, (max, s) => s.id > max ? s.id : max) + 1;
    _nextDiaryId =
        _diaries.fold<int>(7000, (max, d) => d.id > max ? d.id : max) + 1;
  }
}
