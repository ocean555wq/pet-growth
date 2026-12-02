import 'package:flutter/foundation.dart';

/// 构建期注入的运行参数。
///
/// API_BASE 默认指向 Android 模拟器访问宿主机的地址。
/// USE_MOCK 默认等于 [kDebugMode]：debug 直接跑本地 Mock；
/// release / profile 未显式传参时走真实后端，避免发布包误连 Mock。
class Env {
  const Env._();

  static const String apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'http://10.0.2.2:8080',
  );

  static const bool useMock = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: kDebugMode,
  );
}
