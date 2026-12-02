import 'dart:math';

import 'package:dio/dio.dart';

import 'mock_control.dart';
import 'mock_store.dart';

/// 拦截器 5：USE_MOCK=true 时挂载。
///
/// 每个响应延迟 200–500ms（测试可经 [MockControl.useFixedDelay] 固定）；
/// `resolve(response, true)` 保证后续的剥壳、刷新与日志拦截器仍然生效，
/// 从而让 Mock 期也能验证 401 静默刷新链路。
class MockInterceptor extends Interceptor {
  MockInterceptor({MockStore? store})
      : _store = store ?? storeOverride ?? MockStore.instance;

  /// 测试专用：替换所有 MockInterceptor 使用的仓库，避免用例间共享单例状态。
  static MockStore? storeOverride;

  final MockStore _store;
  final Random _random = Random();

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final delay = MockControl.delayOverride ??
        Duration(milliseconds: 200 + _random.nextInt(301));
    await Future<void>.delayed(delay);
    final result = _store.handle(options);
    handler.resolve(
      Response<dynamic>(
        requestOptions: options,
        statusCode: result.status,
        data: result.body,
      ),
      true,
    );
  }
}
