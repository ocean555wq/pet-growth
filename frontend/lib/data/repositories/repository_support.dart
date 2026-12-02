import '../../core/api_exception.dart';
import '../../core/error_code.dart';
import '../../core/result.dart';

/// 把 ApiClient 抛出的异常收敛成 Result，避免任何 DioException 泄漏到页面。
Future<Result<T>> guard<T>(Future<T> Function() action) async {
  try {
    return Result.success(await action());
  } on ApiException catch (error) {
    return Result.failure(error);
  } catch (error) {
    return Result.failure(
      ApiException(
        code: ErrorCode.serverError,
        serverMessage: error.toString(),
      ),
    );
  }
}

Map<String, dynamic> asMap(dynamic data) {
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  throw ApiException(code: ErrorCode.serverError, serverMessage: '响应结构异常');
}

List<dynamic> asList(dynamic data) {
  if (data is List) return data;
  throw ApiException(code: ErrorCode.serverError, serverMessage: '响应结构异常');
}
