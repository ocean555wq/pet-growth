import 'error_code.dart';

/// 业务/网络异常的统一形态。
///
/// [serverMessage] 原样保留服务端 message，仅供日志与兜底展示；
/// 页面一律使用 [userMessage]（本地文案优先）。
class ApiException implements Exception {
  const ApiException({
    required this.code,
    this.httpStatus,
    this.serverMessage,
  });

  final int code;
  final int? httpStatus;
  final String? serverMessage;

  String get userMessage =>
      ErrorCode.messageFor(code, serverMessage: serverMessage);

  bool get isTokenExpired => code == ErrorCode.tokenInvalid;

  bool get isNetworkError => code == ErrorCode.networkError;

  @override
  String toString() =>
      'ApiException(code: $code, httpStatus: $httpStatus, message: $userMessage)';
}
