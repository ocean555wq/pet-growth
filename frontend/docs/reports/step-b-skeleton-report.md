# B 步报告：Flutter 工程骨架与接口契约层

- 日期：2026-12-02
- 工程：`D:\dev\pet_growth_app`
- 工具链：Flutter 3.50.1 / Dart 3.14.0 / JDK 17.0.18+8 / Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20
- 依据：`docs/api-contract.md`（V1.3；V1.2 原文未改，2026-12-02 按复审 D2 修订为 V1.3，见 §8）
- 范围：仅 Android 客户端；全部接口走本地 Mock；不写业务 UI（占位页 = Scaffold + 标题）

## 1. 结论

B 步（代码骨架）完成，编译链路打通：

| 验证项 | 结果 |
|---|---|
| `flutter analyze` | 0 error / 0 warning，13 条 info（全部为 `package:flutter/material.dart` 弃用提示） |
| `flutter test` | 21 个测试全部通过：占位页 1 个 + `test/contract/mock_contract_test.dart` 20 个契约用例 |
| `./gradlew assembleDebug` | BUILD SUCCESSFUL（3m43s），产物 `build/app/outputs/flutter-apk/app-debug.apk`（154 MB，3 种 ABI 的 debug 包） |
| Mock 契约验证 | `test/contract/mock_contract_test.dart` 可复跑，覆盖登录、令牌、权限、隔离、上传、样本、分页排序、日期 |

未执行项：`flutter run` 上模拟器、UI 级验收 —— 属 C 步，待确认后执行。

## 2. 交付物清单

```
lib/
├─ main.dart                     # ProviderScope → 初始化 intl/secure_storage/sqflite/dio → MaterialApp.router
├─ app/
│  ├─ env.dart                   # API_BASE 默认 http://10.0.2.2:8080；USE_MOCK 默认 true
│  ├─ providers.dart             # Session / ApiClient / 7 个 Repository 的 Riverpod 装配
│  ├─ router.dart                # go_router；登录与家庭守卫；33 条 GoRoute（32 个 FIG 占位页 + /debug）
│  └─ theme.dart                 # Material 3 暖色主题：米白底 + 陶土色主色，页面不写死颜色
├─ core/
│  ├─ api_path.dart              # 契约 §2–§8 全部端点（无宠物头像端点）
│  ├─ error_code.dart            # 契约 §9 全部错误码 + 本地中文文案
│  ├─ api_exception.dart         # 网络层异常 → 业务错误码
│  ├─ result.dart                # Result<T>（成功/失败）
│  ├─ api_client.dart            # Dio 封装，统一返回 Result<T>；onAuthLost / onFamilyLost 回调
│  ├─ api_interceptors.dart      # 鉴权头 / 信封解包 / 401 单飞刷新 / 10004、20007、20008 精确分支 / 脱敏日志
│  ├─ session.dart               # SessionController + SessionSnapshot，驱动路由守卫
│  ├─ widgets/placeholder_page.dart
│  └─ mock/
│     ├─ mock_store.dart         # 内存版契约实现（1735 行），含全部种子数据与错误分支
│     ├─ mock_interceptor.dart   # USE_MOCK 时挂入 Dio 链路
│     └─ mock_control.dart       # 演练开关（如强制 access token 过期一次）
├─ data/
│  ├─ models/                    # 7 个 freezed 模型文件、18 个类，覆盖附录 A 的 8 个实体及 4 个分页/结果包装类
│  │  ├─ user / auth_result / family / pet / photo / diary / recognize_config
│  │  ├─ json_converters.dart    # 严格 yyyy-MM-dd HH:mm:ss / yyyy-MM-dd，禁用 DateTime.parse
│  │  └─ models.dart             # barrel export
│  ├─ repositories/              # 7 个 abstract + Remote 实现 + repository_support
│  └─ local/
│     ├─ secure_store.dart       # flutter_secure_storage：会话快照读写
│     └─ app_database.dart       # sqflite：pet_feature / cached_file，getCacheSize / clearCache
├─ features/
│  ├─ auth/                      # 登录（含 3 个临时入口）、注册占位页
│  ├─ debug/debug_page.dart      # 调试面板：会话/令牌/家庭（AT-08 四动作）+ 32 条路由跳转
│  ├─ family / pet / recognize / album / diary / me   # 全部占位页
└─ ml/README.md                  # 识别支线占位说明（V1 不实现）
assets/mock/photo_1..3.png       # Mock 本地图片（640×640）
build.yaml                       # json_serializable 全局：explicit_to_json / include_if_null
```

## 3. 契约覆盖

### 3.1 接口地址（`ApiPath`）

`ApiPath` 用 23 个常量/构造函数覆盖契约 §2–§8 的 **30 个方法端点**：认证 4、家庭与成员 8、宠物 4、样本 3（列表 GET/POST + 删除）、照片 5、日记 5、配置 1；另含 3 个默认排序白名单常量。按要求**不含**宠物头像相关端点，`Pet.avatarUrl` 恒为 null 且无任何头像上传代码。

### 3.2 错误码（`ErrorCode`）

契约 §9 全量 23 个业务码（0 / 1xxxx / 2xxxx / 3xxxx / 4xxxx / 40300 / 5xxxx / 90000）均映射了中文文案；仅网络层额外定义了本地兜底码 `-1`（不出现于契约）。页面展示统一 `ErrorCode.messageFor`，未知码才回退服务端 message。

### 3.3 Mock 场景（§11）

已实现并由 `test/contract/mock_contract_test.dart` 覆盖：

- 登录：正确密码 200；错误密码与不存在的账号均返回 `401 / 10002`（不区分，防账号枚举）；`10001` 仅用于注册时“账号已注册”
- Token：access 过期 → 401 / 10003 → 客户端单飞静默刷新 → 重放原请求成功；refresh 轮换后旧 refresh 失效；登出后旧令牌立即失效
- 重启保持登录（D1）：Mock 令牌自描述为 `mock-a.<userId>.<random>`，进程重启后内存映射为空，仍可从字符串恢复身份
- 家庭：当前家庭含 2 名成员且管理员角色正确；普通成员越权操作 403 / 40300；唯一管理员退出 409 / 20004；解散时名称不匹配 422 / 20005；无效邀请码 422 / 20002；无家庭访问 20008
- 家庭级变更（D2 / 契约 V1.3）：移除成员、退出、转让、解散**不再吊销令牌**；被移除/已退出者后续请求返回 `20008`，解散后返回 `20007`，转让后双方保持登录且角色即时生效
- 宠物与照片：2 只宠物；照片总数 48 张（咪咪 45 + 旺财 3），按 shotDate 三个月分布不均；分页 page/size/sort 白名单校验，`asc|desc` 方向实际生效
- 参考样本：咪咪 5 张、旺财 3 张；重复登记 409 / 50002；照片关联样本时改归属/删除 409 / 50003；删除样本（含不存在/跨家庭）幂等 204
- 上传：multipart + clientRequestId 幂等（重发返回同一 photoId）；新增 ID 从 9049 起，不与种子冲突；按大小（10 MB）与扩展名（jpg/jpeg/png/heic）模拟校验；约 10% 概率注入 422 / 50201（在校验之后）
- 日记：6 篇（宠物 101 有 4 篇），详情/删除分支可用
- 配置：识别阈值 0.78 / 本地识别基线 0.05 / 窗口 5 / 最大 2 等字段与契约一致
- 通用：所有响应 200–500 ms 随机延迟；信封 `{code,message,data,traceId}`，无数据时省略 data

> Mock 不做真实解码，10 MB 与 MIME 仅按大小和扩展名模拟；真实校验由后端负责。

种子 ID：家庭 10、用户 1/2、宠物 101/102、照片 9001–9048、样本 501–508、日记 7001–7006。

## 4. 依赖与代码生成

运行时依赖与任务清单一致，仅代码生成相关版本上调：

| 包 | 解析版本 | 说明 |
|---|---|---|
| freezed | 4.0.3 | 2.x 锁定 analyzer 7.x，无法解析 Dart 3.14 语法，必须 3.x+ |
| freezed_annotation | 3.1.0 | 配合 freezed 4 |
| json_serializable | 6.15.2 | 兼容新版 analyzer |
| build_runner | 2.17.1 | 新版已移除 `--delete-conflicting-outputs` 参数 |
| json_annotation | 4.12.0 | json_serializable 6.15 要求 ≥ 4.12.0 |

配套变更：

- 模型统一 `abstract class X with _$X`（freezed 4 不再向生成类传递类级 `@JsonSerializable`）
- 根目录 `build.yaml` 全局配置 `explicit_to_json: true`、`include_if_null: false`
- 可空时间字段使用 `formatDateTimeOrNull` / `formatDateOrNull`，保证 null 时省略字段而非序列化报错

## 5. 构建环境问题与处理（已写入 `docs/env.md`）

| 问题 | 原因 | 处理 |
|---|---|---|
| Kotlin 增量编译报 `different roots` | 工程在 D 盘、pub 缓存在 C 盘 | `android/gradle.properties` 设 `kotlin.incremental=false` |
| `assembleDebug` 卡在 `:app:compileDebugKotlin` 无输出（连 108.177.98.207:443） | Gradle 进程环境缺少 `FLUTTER_STORAGE_BASE_URL`，引擎产物从 Google 存储下载 | 构建前 `export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`（注册表用户变量不保证进当前 shell） |
| 首次构建自动安装 CMake 3.22.1 | `path_provider_android 2.3.1` 的新 JNI 实现引入 `jni` / `jni_flutter`，需 native 构建 | 自动完成，无需干预 |
| 13 条 info：`package:flutter/material.dart` 已弃用 | Flutter 3.50 推荐 `package:material_ui/material_ui.dart`，但它是独立 pub 包，不在契约依赖清单 | 保持 `flutter/material.dart` 与 info 提示，后续统一迁移时再加依赖 |

## 6. 复现步骤

```bash
export PATH="/d/flutter/bin:$PATH"
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

cd /d/dev/pet_growth_app
flutter pub get
dart run build_runner build          # 仅在改动模型后需要
flutter analyze                      # 期望 0 error / 0 warning
flutter test                         # 期望 All tests passed
cd android && ./gradlew assembleDebug
```

## 7. 与任务的偏差汇总

1. 代码生成包版本上调（见 §4），运行时依赖未变。
2. 新增根目录 `build.yaml`、模型类 `abstract` 声明。
3. `kotlin.incremental=false`（环境限制）。
4. 额外文件：`core/session.dart`、`core/widgets/placeholder_page.dart`、`app/providers.dart`、`core/mock/mock_control.dart`、`features/debug/debug_page.dart`、`data/models/json_converters.dart`、`models.dart`、`repository_support.dart`、`test/contract/mock_contract_test.dart` —— 均服务于骨架可运行性与可验证性（守卫、调试面板、占位复用、契约回归）。
5. 保留 13 条 material 弃用 info，未新增 `material_ui` 依赖。
6. 识别支线 **V1 延期，不引入 `tflite_flutter`**（复审 D9）：`lib/ml/README.md` 已说明，后续识别支线单独开工。
7. 上传未显式指定 `contentType`：Dio 5.11 的 `MultipartFile.fromFile` 按扩展名推断，仅扩展名缺失/未知时回退 `application/octet-stream`；上传页可后续按需显式传 `MediaType`。
8. Mock 增加测试入口 `MockStore.forTest({seed})` / `resetForTest()` 与 `MockControl.resetForTest()`，生产链路仍使用单例 `MockStore.instance`。
9. 契约升级到 V1.3：仅账号级变化失效令牌，家庭级变化改由鉴权按数据库成员关系返回 20008 / 20007（详见 §8）。

## 8. 复审返工记录（2026-12-02）

按 `docs/reports/step-b-revision-report.md` 的推荐决策（D1–D12）完成返工：

| 编号 | 处理结果 |
|---|---|
| B-R1 照片 ID 冲突 | `_seed()` 结束按实际最大值同步 `_nextPhotoId` 等三个序列；契约测试“上传 → 按返回 ID 查详情”覆盖 |
| B-R2 重启登录不成立 | 采用 D1：Mock 令牌自描述 `mock-a.<userId>.<random>`，`_revoked` 集合拦截已吊销令牌；测试验证重启后可恢复身份 |
| B-R3 报告事实错误 | 已改写 §3.3 登录语义（10002 用于账号不存在与密码错误） |
| B-R4 可验证性缺口 | 采用 D5：新增 `test/contract/mock_contract_test.dart`（20 个用例），`MockStore.forTest(seed)` 隔离状态、固定随机 |
| B-R5 端点计数口径 | 已改写 §3.1（23 个常量覆盖 30 个方法端点） |
| B-R6 模型计数口径 | 已改写 §2/§3（7 个模型文件、18 个类） |
| B-R7 上传校验差距 | 采用 D7：10 MB 大小 + 扩展名白名单；随机失败移至校验之后；报告注明不做真实解码 |
| B-R8 403 分支缺失 | 采用 D8：`10004` 清会话、`20007/20008` 清家庭上下文，按错误码精确判断；`20007` 在 V1.3 下已可达 |
| B-R9 令牌失效范围 | 采用 D2：契约 V1.3，仅账号级变化 bump `token_version`；Mock 移除转让/解散/移除/退出的吊销 |
| B-R10.1 样本删除语义 | 采用 D6：不存在/跨家庭一律幂等 204，不新增错误码 |
| B-R10.2 排序方向 | 采用 D10：三个列表均解析并应用 `字段,asc\|desc` |
| B-R10.3 `myRole` 丢失 | 采用 D11：`Family` 增加可空 `myRole` 并重新生成代码 |
| B-R10.4 识别依赖 | 采用 D9：不引入 `tflite_flutter`，偏差表已登记 |
| B-R10.5 contentType 口径 | 采用 D12：不改代码，报告已按 Dio 5.11 实际行为修正 |
| B-R10.6 refresh 不校验停用 | `_refresh` 增加 `status == 0` 校验，返回 10004 并吊销该 refresh |
| B-R11 双模拟器无效 | 采用 D3：C 步改为**同一设备切换账号**验证成员变更 |
| B-R12 AT-08 无入口 | 采用 D4：调试面板新增移除/转让/退出/解散四个动作 |

一致性说明：

- 已安装设备 secure storage 中的旧 48 位十六进制 Mock 令牌无法被新格式解析，升级后会触发一次重新登录（一次性成本）。
- 被吊销的旧令牌在进程重启后理论上会“复活”（`_revoked` 为进程内集合），Mock 单账号场景不可达，真实后端不存在该问题。

## 9. 待确认（进入 C 步前）

1. 是否进入 C 步验收：`flutter run` 到 emulator-5554 → 落 /login；调试面板遍历 32 路由；Mock 登录**重启后仍落 /pets**（D1 已实现）；错误密码 SnackBar 显示中文错误码文案（不出现 DioException）；强制 access 过期触发静默刷新并重放成功；设计图 32 张核对。
2. 成员管理验收改为**同一设备切换账号**（登录页/调试面板切换小林与阿May），通过调试面板的家庭四动作执行移除、转让、退出、解散。
3. 登录成功自动落 /pets 的逻辑已实现，确认无需额外首页入口。

## 10. 下一步

C 步验收（需用户确认后执行），验收结果将另行输出报告。
