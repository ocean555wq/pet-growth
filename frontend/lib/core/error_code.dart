/// 契约 §9 的全部错误码与本地中文文案。
///
/// 页面展示错误时一律走 [ErrorCode.messageFor]，只在遇到未知 code 时才回退
/// 服务端 message，避免把技术信息直接抛给用户。
class ErrorCode {
  const ErrorCode._();

  static const int ok = 0;

  static const int paramInvalid = 10005;
  static const int accountExists = 10001;
  static const int badCredentials = 10002;
  static const int tokenInvalid = 10003;
  static const int accountDisabled = 10004;

  static const int familyExists = 20001;
  static const int inviteInvalid = 20002;
  static const int memberNotFound = 20003;
  static const int lastAdmin = 20004;
  static const int familyNameMismatch = 20005;
  static const int memberAlreadyAdmin = 20006;
  static const int familyDissolved = 20007;
  static const int noFamily = 20008;

  static const int petNotFound = 30001;
  static const int sampleNotEnough = 40001;
  static const int forbidden = 40300;

  static const int photoNotFound = 50001;
  static const int sampleExists = 50002;
  static const int photoLinkedSample = 50003;
  static const int diaryNotFound = 50004;
  static const int uploadRejected = 50201;

  static const int serverError = 90000;

  /// 客户端本地兜底码（不出现在契约中，仅用于网络层异常）。
  static const int networkError = -1;

  static const Map<int, String> _messages = {
    ok: '成功',
    paramInvalid: '提交内容不合法，请检查后重试',
    accountExists: '该账号已被注册',
    badCredentials: '账号或密码不正确',
    tokenInvalid: '登录状态已失效，请重新登录',
    accountDisabled: '账号已停用',
    familyExists: '你已加入家庭，不能重复创建或加入',
    inviteInvalid: '邀请码无效或已过期',
    memberNotFound: '成员不存在或不属于本家庭',
    lastAdmin: '当前操作会失去唯一管理员，无法执行',
    familyNameMismatch: '家庭名称不匹配',
    memberAlreadyAdmin: '该成员已经是管理员',
    familyDissolved: '家庭已解散',
    noFamily: '你还没有加入家庭',
    petNotFound: '宠物不存在',
    sampleNotEnough: '参考样本数量不足，暂时无法识别',
    forbidden: '你没有操作权限',
    photoNotFound: '照片不存在',
    sampleExists: '该照片已登记为参考样本',
    photoLinkedSample: '照片已关联参考样本，请先解除',
    diaryNotFound: '日记不存在',
    uploadRejected: '文件过大或格式不支持',
    serverError: '服务异常，请稍后重试',
    networkError: '网络连接失败，请检查网络后重试',
  };

  static String messageFor(int code, {String? serverMessage}) {
    final local = _messages[code];
    if (local != null) return local;
    if (serverMessage != null && serverMessage.trim().isNotEmpty) {
      return serverMessage;
    }
    return '操作失败，请稍后重试';
  }
}
