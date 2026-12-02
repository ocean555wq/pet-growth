/// 契约 §2–§8 的全部接口地址。
///
/// 业务代码禁止出现 URL 字符串字面量，统一从这里取。
/// 宠物头像接口 V1 不实现，因此这里不提供。
class ApiPath {
  const ApiPath._();

  static const String prefix = '/api/v1';

  static const String register = '$prefix/auth/register';
  static const String login = '$prefix/auth/login';
  static const String refresh = '$prefix/auth/refresh';
  static const String logout = '$prefix/auth/logout';

  static const String familyCurrent = '$prefix/families/current';
  static const String families = '$prefix/families';
  static const String familyJoin = '$prefix/families/join';
  static const String inviteCode = '$prefix/families/invite-code';
  static const String familyLeave = '$prefix/families/leave';
  static const String familyDissolve = '$prefix/families/dissolve';
  static String familyMember(int userId) =>
      '$prefix/families/members/$userId';
  static String familyMemberTransfer(int userId) =>
      '$prefix/families/members/$userId/transfer';

  static const String pets = '$prefix/pets';
  static String pet(int petId) => '$prefix/pets/$petId';
  static String petSamples(int petId) => '$prefix/pets/$petId/samples';
  static String petPhotos(int petId) => '$prefix/pets/$petId/photos';
  static String petDiaries(int petId) => '$prefix/pets/$petId/diaries';

  static String sample(int sampleId) => '$prefix/samples/$sampleId';

  static const String photos = '$prefix/photos';
  static String photo(int photoId) => '$prefix/photos/$photoId';

  static const String diaries = '$prefix/diaries';
  static String diary(int diaryId) => '$prefix/diaries/$diaryId';

  static const String recognizeConfig = '$prefix/config/recognize';

  static const String photoDefaultSort = 'shotDate,desc';
  static const String diaryDefaultSort = 'createdAt,desc';
  static const String sampleDefaultSort = 'createdAt,desc';
}
