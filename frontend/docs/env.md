# 开发环境基线

> 排查环境问题时先对照本文件；变更后同步更新。

## Flutter / Dart

| 项 | 实际值 | 备注 |
|---|---|---|
| Flutter | 3.50.1（stable，2026-11-18 构建 ae9b586f34） | 安装在 `D:\flutter`，已加入用户 PATH |
| Dart | 3.14.0 | 与《技术选型说明》§3 的 `sdk: ">=3.14.0 <4.0.0"` 一致 |
| DevTools | 2.61.0 | — |
| 镜像 | `PUB_HOSTED_URL=https://pub.flutter-io.cn`；`FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` | — |

## Android 构建链

| 项 | 实际值 | 备注 |
|---|---|---|
| JDK | Temurin 17.0.18+8 | 未升级，符合文档 JDK 17 |
| Gradle | 9.5.0 | wrapper；发行包走 `mirrors.cloud.tencent.com` |
| AGP | 9.3.1 | `android/settings.gradle.kts` |
| Kotlin | 2.4.20 | 同上 |
| compileSdk | 36 | Flutter 默认（`FlutterExtension.kt`） |
| minSdk | 24 | 同上 |
| targetSdk | 36 | 同上 |
| NDK | 28.2.13676358 | 手动安装于 `%LOCALAPPDATA%\Android\Sdk\ndk\` |
| SDK 根目录 | `C:\Users\Administrator\AppData\Local\Android\Sdk` | cmdline-tools / platforms 35、36 |
| Maven 镜像 | 阿里云 google/central/gradle-plugin/public | 已写入项目 `settings.gradle.kts`、`build.gradle.kts` 及 Flutter 内置 gradle 插件工程 |

## 模拟器

| AVD | 设备型号 | Android | API | ABI | 页面大小 | 用途 |
|---|---|---|---|---|---|---|
| `petgd_api35` | sdk_gphone16k_x86_64（Pixel 6 皮肤） | 15 | 35 | x86_64 | 16 KB | 日常调试（emulator-5554） |
| `petgd_api35_b` | 同上 | 15 | 35 | x86_64 | 16 KB | 第二账号 / 成员管理联调（emulator-5556） |

- 宿主机通过 `10.0.2.2` 访问 localhost，默认 `API_BASE=http://10.0.2.2:8080`。
- 识别性能测试注意：模拟器为软件 GPU + x86_64，不能代表真机性能；16 KB 页镜像适合验证 native 库对齐。

## 构建注意事项（2026-12-01 实测）

| 现象 | 原因 | 处理 |
|---|---|---|
| `:image_picker_android:compileDebugKotlin` 报 `Could not close incremental caches … this and base files have different roots` | 工程在 `D:\dev\pet_growth_app`，pub 缓存在 `C:\Users\…\Pub\Cache`，Kotlin 增量编译无法跨盘计算相对路径 | `android/gradle.properties` 设 `kotlin.incremental=false` |
| `flutter pub get` 长时间无输出 | 当前 shell 未带镜像环境变量 | 先 `export PUB_HOSTED_URL=https://pub.flutter-io.cn FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` |
| `flutter analyze` 提示 `package:flutter/material.dart is deprecated` | Flutter 3.50 起官方推荐 `package:material_ui/material_ui.dart`。注意 `material_ui` 是**独立 pub 包**（SDK 内不含，需在 pubspec 显式依赖），不在本次契约依赖清单内 | 仅 info 级（13 条）；按依赖清单保持 `flutter/material.dart`，后续统一迁移时再加 `material_ui` 依赖 |
| `gradlew assembleDebug` 卡在 `:app:compileDebugKotlin` 无输出，`netstat` 显示连着 `108.177.98.207:443` | Gradle 进程环境里没有 `FLUTTER_STORAGE_BASE_URL`，Flutter 引擎产物改从 `storage.googleapis.com` 下载，国内极慢 | 执行 Gradle 前 `export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`（注册表用户变量不一定进当前 shell），引擎 jar 即走国内 CDN |
| 首次构建自动安装 CMake 3.22.1 到 SDK | `path_provider_android 2.3.1` 的新 JNI 实现引入 `jni` / `jni_flutter` 插件，需要 native 构建 | 自动完成，无需手工干预 |

实测结果（2026-12-02）：`./gradlew assembleDebug` 成功，产物 `build/app/outputs/flutter-apk/app-debug.apk`（约 153 MB，含 3 种 ABI）；`flutter analyze` 0 error / 0 warning / 13 info；`flutter test` 通过。

代码生成（freezed / json_serializable）：

| 包 | 解析版本 | 说明 |
|---|---|---|
| freezed | 4.0.3 | freezed 2.x 依赖 analyzer 7.x，无法解析 Dart 3.14 语法（dot shorthand），必须 3.x+ |
| freezed_annotation | 3.1.0 | 配合 freezed 4 |
| json_serializable | 6.15.2 | 旧版对 `toJson` 可空参数校验更宽松 |
| build_runner | 2.17.1 | 新版已移除 `--delete-conflicting-outputs`（传了只告警） |
| json_annotation | 4.12.0 | json_serializable 6.15 要求 ≥4.12.0 |

模型类统一 `abstract class X with _$X`；`explicitToJson` / `includeIfNull` 通过根目录 `build.yaml` 全局配置。
