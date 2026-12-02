import 'api_exception.dart';

/// 业务层统一返回结构：成功带数据，失败只带 [ApiException]。
class Result<T> {
  const Result._(this.data, this.error);

  final T? data;
  final ApiException? error;

  bool get isSuccess => error == null;

  bool get isFailure => error != null;

  T requireData() {
    final value = data;
    if (value == null) {
      throw StateError('Result 为成功状态但 data 为空');
    }
    return value;
  }

  static Result<T> success<T>(T data) => Result<T>._(data, null);

  static Result<T> failure<T>(ApiException error) => Result<T>._(null, error);
}
