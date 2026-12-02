import 'package:dio/dio.dart';

import '../data/local/secure_store.dart';
import 'api_exception.dart';
import 'api_interceptors.dart';
import 'error_code.dart';
import 'mock/mock_interceptor.dart';

/// 统一 HTTP 入口。
///
/// 拦截器顺序：日志 → 鉴权头 → Mock（可选）→ 剥壳 → 刷新重放。
/// 业务层只拿到剥壳后的 data，异常统一为 [ApiException]。
class ApiClient {
  ApiClient({
    required String baseUrl,
    required SecureStore store,
    required Future<void> Function(int? code) onAuthLost,
    required Future<void> Function(int code) onFamilyLost,
    bool useMock = false,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 30),
        headers: <String, dynamic>{'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.addAll(<Interceptor>[
      LoggingInterceptor(),
      AuthHeaderInterceptor(store),
      if (useMock) MockInterceptor(),
      UnwrapInterceptor(),
      TokenRefreshInterceptor(
        retryDio: _dio,
        refreshDio: _createRefreshDio(baseUrl, useMock: useMock),
        store: store,
        onAuthLost: onAuthLost,
        onFamilyLost: onFamilyLost,
      ),
    ]);
  }

  /// 刷新走独立 Dio：绕过剥壳与刷新拦截器，但 Mock 模式必须同样挂 Mock，
  /// 否则刷新请求会打到真实端口导致静默刷新永远失败。
  Dio _createRefreshDio(String baseUrl, {required bool useMock}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
    if (useMock) dio.interceptors.add(MockInterceptor());
    return dio;
  }

  late final Dio _dio;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _execute(() => _dio.get<dynamic>(path, queryParameters: query));

  Future<dynamic> post(String path, {Object? data}) =>
      _execute(() => _dio.post<dynamic>(path, data: data));

  Future<dynamic> patch(String path, {Object? data}) =>
      _execute(() => _dio.patch<dynamic>(path, data: data));

  Future<dynamic> delete(String path, {Object? data}) =>
      _execute(() => _dio.delete<dynamic>(path, data: data));

  Future<dynamic> upload(String path, FormData formData) =>
      _execute(() => _dio.post<dynamic>(path, data: formData));

  Future<dynamic> _execute(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (error) {
      throw _mapError(error);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiException(
        code: ErrorCode.serverError,
        serverMessage: error.toString(),
      );
    }
  }

  ApiException _mapError(DioException error) {
    final inner = error.error;
    if (inner is ApiException) return inner;

    final response = error.response;
    final body = response?.data;
    if (body is Map && body['code'] is int) {
      return ApiException(
        code: body['code'] as int,
        httpStatus: response?.statusCode,
        serverMessage: body['message'] as String?,
      );
    }

    const networkTypes = <DioExceptionType>{
      DioExceptionType.connectionError,
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    };
    if (response == null || networkTypes.contains(error.type)) {
      return ApiException(
        code: ErrorCode.networkError,
        httpStatus: response?.statusCode,
        serverMessage: error.message,
      );
    }
    return ApiException(
      code: ErrorCode.serverError,
      httpStatus: response.statusCode,
      serverMessage: error.message,
    );
  }
}
