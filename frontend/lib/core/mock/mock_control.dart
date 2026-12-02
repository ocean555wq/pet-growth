/// 验收辅助开关：让下一次受保护请求返回 401 10003，
/// 用于验证客户端静默刷新与重放逻辑。
class MockControl {
  const MockControl._();

  static bool _expireAccessOnce = false;

  /// 测试专用：把 Mock 延迟固定为指定值（默认 200–500ms 随机）。
  /// 验证并发单飞时置为 [Duration.zero]，让多个 401 落在同一批次。
  static Duration? _delayOverride;

  /// 测试专用：累计成功签发的刷新次数，用于断言单飞只刷新一次。
  static int _refreshCount = 0;

  /// 验收辅助：让下一次上传在参数校验通过后返回 50201，用于验证 FIG.27。
  static bool _failNextUpload = false;

  static void expireAccessOnce() {
    _expireAccessOnce = true;
  }

  static bool consumeExpireAccessOnce() {
    if (!_expireAccessOnce) return false;
    _expireAccessOnce = false;
    return true;
  }

  static Duration? get delayOverride => _delayOverride;

  static void useFixedDelay(Duration delay) {
    _delayOverride = delay;
  }

  static int get refreshCount => _refreshCount;

  static void recordRefresh() {
    _refreshCount++;
  }

  static void failNextUploadOnce() {
    _failNextUpload = true;
  }

  static bool consumeFailNextUpload() {
    if (!_failNextUpload) return false;
    _failNextUpload = false;
    return true;
  }

  static void resetForTest() {
    _expireAccessOnce = false;
    _delayOverride = null;
    _refreshCount = 0;
    _failNextUpload = false;
  }
}
