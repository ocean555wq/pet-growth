# pet_growth_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## 运行与构建参数

- Mock（默认，debug 构建）：`flutter run -d emulator-5554`
- 联调真实后端：`flutter run --dart-define=USE_MOCK=false --dart-define=API_BASE=http://<host>:8080`
- 发布构建（本期不出包，仅固化命令）：`flutter build apk --release --dart-define=USE_MOCK=false --dart-define=API_BASE=https://<host>`

`USE_MOCK` 默认值等于 `kDebugMode`：debug 默认 Mock，release / profile 默认真实后端；显式 `--dart-define` 优先。调试面板顶部会显示当前数据源与 `API_BASE`。
