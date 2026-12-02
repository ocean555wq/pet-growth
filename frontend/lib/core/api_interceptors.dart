import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../data/local/secure_store.dart';
import 'api_exception.dart';
import 'api_path.dart';
import 'error_code.dart';

/// 拦截器 4：debug 日志，只记录 method / url / 耗时 / code，
/// 不打印请求体、Authorization 与任何令牌明文。
class LoggingInterceptor extends Interceptor {
  static const String _startKey = '__start_us__';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now().microsecondsSinceEpoch;
    if (kDebugMode) {
      debugPrint('[API] -> ${options.method} ${options.uri}');
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      debugPrint(
        '[API] <- ${response.statusCode} '
        '${response.requestOptions.method} ${response.requestOptions.uri} '
        '${_elapsedMs(response.requestOptions)} '
        'code=${_codeOf(response.data)}',
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final code = err.error is ApiException
          ? (err.error! as ApiException).code
          : _codeOf(err.response?.data);
      debugPrint(
        '[API] !! ${err.response?.statusCode} '
        '${err.requestOptions.method} ${err.requestOptions.uri} '
        '${_elapsedMs(err.requestOptions)} '
        'code=$code type=${err.type.name}',
      );
    }
    handler.next(err);
  }

  String _elapsedMs(RequestOptions options) {
    final start = options.extra[_startKey];
    if (start is! int) return '?ms';
    final cost = (DateTime.now().microsecondsSinceEpoch - start) ~/ 1000;
    return '${cost}ms';
  }

  Object? _codeOf(dynamic data) {
    if (data is Map) return data['code'];
    return null;
  }
}

/// 拦截器 1：从 secure storage 读取 accessToken 并附加 Bearer 头。
class AuthHeaderInterceptor extends Interceptor {
  AuthHeaderInterceptor(this._store);

  final SecureStore _store;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _store.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// 拦截器 2：剥壳。code == 0 时把 data 交给上层，否则抛出 [ApiException]。
class UnwrapInterceptor extends Interceptor {
  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final body = response.data;
    if (body is Map && body.containsKey('code')) {
      final code = body['code'];
      if (code is int && code == ErrorCode.ok) {
        response.data = body['data'];
        handler.next(response);
        return;
      }
      final exception = ApiException(
        code: code is int ? code : ErrorCode.serverError,
        httpStatus: response.statusCode,
        serverMessage: body['message'] as String?,
      );
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: exception,
        ),
        true,
      );
      return;
    }
    handler.next(response);
  }
}

/// 拦截器 3：401 / 10003 时静默刷新一次并重放；刷新失败清会话。
///
/// 同时处理 §2.5 的账号停用（10004）与家庭解散/被移出（20007 / 20008）。
/// 并发多个 401 通过 Completer 单飞，只发一次刷新请求。
class TokenRefreshInterceptor extends Interceptor {
  TokenRefreshInterceptor({
    required this._retryDio,
    required this._refreshDio,
    required this._store,
    required this._onAuthLost,
    required this._onFamilyLost,
  });

  static const String _retriedKey = '__retried__';
  static const Set<String> _noRefreshSuffixes = {
    '/auth/login',
    '/auth/register',
    '/auth/refresh',
  };

  final Dio _retryDio;
  final Dio _refreshDio;
  final SecureStore _store;
  final Future<void> Function(int? code) _onAuthLost;
  final Future<void> Function(int code) _onFamilyLost;

  Completer<String?>? _refreshing;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final path = options.uri.path;
    final status = err.response?.statusCode;
    final exception = err.error is ApiException ? err.error! as ApiException : null;
    final body = err.response?.data;
    final code = exception?.code ??
        (body is Map && body['code'] is int ? body['code'] as int : null);

    // 精确按错误码分支，不能按“任意 403”判断：40300 是业务权限错误，必须原样上抛。
    if (code == ErrorCode.accountDisabled) {
      await _store.clear();
      await _onAuthLost(code);
      handler.next(err);
      return;
    }
    if (code == ErrorCode.familyDissolved || code == ErrorCode.noFamily) {
      await _onFamilyLost(code!);
      handler.next(err);
      return;
    }

    final needsRefresh = status == 401 || code == ErrorCode.tokenInvalid;
    final isAuthEndpoint =
        _noRefreshSuffixes.any((suffix) => path.endsWith(suffix));
    final alreadyRetried = options.extra[_retriedKey] == true;

    if (!needsRefresh || isAuthEndpoint || alreadyRetried) {
      handler.next(err);
      return;
    }

    final refreshToken = await _store.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _clearAndNotify();
      handler.next(err);
      return;
    }

    final newAccessToken = await _refreshAccessToken(refreshToken);
    if (newAccessToken == null) {
      await _clearAndNotify();
      handler.next(err);
      return;
    }

    final retryOptions = options.copyWith(
      extra: <String, dynamic>{...options.extra, _retriedKey: true},
    );
    try {
      final response = await _retryDio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<String?> _refreshAccessToken(String refreshToken) {
    final inFlight = _refreshing;
    if (inFlight != null) return inFlight.future;
    final completer = Completer<String?>();
    _refreshing = completer;
    _performRefresh(refreshToken, completer);
    return completer.future;
  }

  Future<void> _performRefresh(
    String refreshToken,
    Completer<String?> completer,
  ) async {
    try {
      final response = await _refreshDio.post<dynamic>(
        ApiPath.refresh,
        data: <String, dynamic>{'refreshToken': refreshToken},
      );
      final body = response.data;
      if (body is Map && body['code'] == ErrorCode.ok) {
        final data = body['data'];
        if (data is Map) {
          final accessToken = data['accessToken'];
          final newRefreshToken = data['refreshToken'];
          if (accessToken is String &&
              newRefreshToken is String &&
              accessToken.isNotEmpty &&
              newRefreshToken.isNotEmpty) {
            await _store.writeTokens(
              accessToken: accessToken,
              refreshToken: newRefreshToken,
            );
            if (!completer.isCompleted) completer.complete(accessToken);
            return;
          }
        }
      }
      if (!completer.isCompleted) completer.complete(null);
    } catch (_) {
      if (!completer.isCompleted) completer.complete(null);
    } finally {
      if (identical(_refreshing, completer)) _refreshing = null;
    }
  }

  Future<void> _clearAndNotify() async {
    await _store.clear();
    await _onAuthLost(null);
  }
}
