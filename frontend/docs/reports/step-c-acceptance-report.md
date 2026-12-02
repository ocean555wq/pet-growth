# C 步（模拟器验收）报告

| 项 | 内容 |
|---|---|
| 验收对象 | `step-b-revision-report.md` 通过后的工程（Flutter 3.50.1 / Dart 3.14.0，Mock 模式） |
| 验收基线 | 契约 V1.3（复审后勘误至 V1.3.1，仅 20008 状态码说明）；B 步修订报告 §8 的 D1–D12 已落地；运行参数为默认 `USE_MOCK=true`、`API_BASE=http://10.0.2.2:8080` |
| 验收日期 | 2026-12-02 |
| 验收设备 | emulator-5554（Pixel 16k x86_64，Android 模拟器，debug 构建，`adb` 驱动） |
| 验收范围 | 冷启动 / 32 条路由遍历 / 登录与错误文案 / 会话保持 / 静默刷新重放 / AT-08 家庭动作（单机双账号） |
| 验收结论 | **C 步清单全部执行完毕；过程中发现并修复 3 个真实缺陷（其中 1 个会红屏阻断 AT-08）；按 `step-c-revision-report.md` 完成复审修订后，`flutter analyze` 0 error / 0 warning / 15 info，`flutter test` 33 项全部通过。** 解散成功路径未走 UI（中文输入限制），服务端语义与客户端 20007 分支均由测试覆盖（见 §6）。 |
| 证据目录 | `.acceptance/c/`（截图按编号对应；`sheet-1/2/3.png` 为 32 路由拼图核对） |

---

## 1. 验收项与结果总表

| # | C 步验收项 | 结果 | 关键证据 |
|---|---|---|---|
| C1 | 冷启动落 `/login` | 通过 | `01-cold-start.png`（前置：`adb shell pm clear com.petgrowth.pet_growth_app`，确保无残留会话）、`06-fig01-loggedout.png` |
| C2 | 调试面板遍历全部 32 条 FIG 路由 | 通过（32/32） | `fig03.png`～`fig32.png`、`sheet-1/2/3.png` |
| C3 | 错误密码出现中文错误码文案（无 DioException 直出） | 通过：`10002 账号或密码不正确` | `07-wrong-password.png` |
| C4 | Mock 登录跨进程保持，重启后落 `/pets` | 通过 | `17-restart-persistence.png`（前置：已用 Mock 登录且家庭存在） |
| C5 | 强制 access 过期 → 静默刷新 + 重放 | 通过：`静默刷新并通过重放拿到 2 只宠物`（修复后）；并发单飞由测试验证（3 个并发 401 只触发 1 次刷新） | `11-silent-refresh.png`（修复前失败）、`23-silent-refresh-fixed.png`（修复后）、`api_client_refresh_test.dart` 单飞用例 |
| C6 | 登录守卫：无 token → `/login`；无家庭 → `/family/setup`；有家庭访问 `/login`、`/register` → `/pets`；`/debug` 恒可达 | 通过 | `34-restart-family-setup.png`、`33-no-family-guard.png`、`sheet-3.png`（FIG.03→FIG.04） |
| C7 | AT-08 单机双账号家庭动作 | **有条件通过**：5 项 UI 验证通过；退出成功、解散成功由契约测试覆盖；解散成功未走 UI | `25-remove-result.png`、`36-transfer-success.png`、`26-leave-20004.png`、`30-after-cancel.png`、`32-dissolve-20005.png`、契约测试 |
| C8 | 32 张设计图核对（骨架期为占位页，核标题 + FIG 编号） | 通过（拼图逐条核对） | `sheet-1/2/3.png` |

---

## 2. 路由遍历明细（32/32）

占位页规则：Scaffold + AppBar 标题 + 居中「占位页 · FIG.xx」。核对内容 = 标题文案与 FIG 编号，全部一致。

| FIG | 路径 | 标题 | 登录态 | 证据 |
|---|---|---|---|---|
| 01 | `/login` | 登录 | 未登录 | `06-fig01-loggedout.png` |
| 02 | `/register` | 注册 | 未登录 | `09-fig02-register.png` |
| 03 | `/family/setup` | 创建 / 加入家庭 | 需登录；无家庭时可达；未登录访问跳 `/login`；有家庭访问跳 `/pets` | `34-restart-family-setup.png` |
| 04 | `/pets` | 家庭空间 · 宠物列表 | 登录 | `fig04.png` |
| 05 | `/family/invite` | 邀请码 | 登录 | `fig05.png` |
| 06 | `/family/members` | 成员操作 | 登录 | `fig06.png`、`check-fig06-center.png` |
| 07 | `/family/members/remove` | 移除成员 | 登录 | `fig07.png` |
| 08 | `/family/members/transfer` | 转让管理员 | 登录 | `fig08.png` |
| 09 | `/family/leave` | 退出家庭 | 登录 | `fig09.png` |
| 10 | `/family/dissolve` | 解散家庭 | 登录 | `fig10.png` |
| 11 | `/me` | 我的 | 登录 | `fig11.png` |
| 12 | `/pets/101` | 宠物档案页 | 登录 | `fig12.png` |
| 13 | `/pets/new` | 添加宠物 | 登录 | `fig13.png` |
| 14 | `/pets/101/edit` | 编辑宠物 | 登录 | `fig14.png` |
| 15 | `/pets/101/readonly` | 只读档案 | 登录 | `fig15.png` |
| 16 | `/pets/switch` | 切换宠物 | 登录 | `fig16.png` |
| 17 | `/pets/101/samples` | 参考样本 | 登录 | `fig17.png` |
| 18 | `/pets/101/samples/insufficient` | 样本不足 | 登录 | `fig18.png` |
| 19 | `/recognize/pick` | 选择照片 | 登录 | `fig19.png` |
| 20 | `/recognize/crop` | 裁剪 | 登录 | `fig20.png` |
| 21 | `/recognize/confirm` | 识别确认 | 登录 | `fig21.png` |
| 22 | `/recognize/reject` | 识别拒绝 | 登录 | `fig22.png` |
| 23 | `/pets/101/photos` | 时间轴 | 登录 | `fig23.png` |
| 24 | `/photos/9001` | 照片详情 | 登录 | `fig24.png` |
| 25 | `/photos/9001/edit` | 编辑照片 | 登录 | `fig25.png` |
| 26 | `/photos/9001/delete` | 删除照片 | 登录 | `fig26.png` |
| 27 | `/upload/failed` | 上传失败 | 登录 | `fig27.png` |
| 28 | `/pets/101/diaries` | 成长日记列表 | 登录 | `fig28.png` |
| 29 | `/diaries/new` | 写日记 | 登录 | `fig29.png` |
| 30 | `/diaries/7001` | 日记详情 | 登录 | `fig30.png` |
| 31 | `/diaries/quick` | 快速记录 | 登录 | `fig31.png` |
| 32 | `/diaries/7001/delete` | 删除日记 | 登录 | `fig32.png` |

守卫补充核对（`sheet-3.png`）：登录态 + 有家庭访问 FIG.03（`/family/setup`）会被重定向回 FIG.04（`/pets`）；登录态访问 FIG.01/02 同样回 `/pets`。

---

## 3. 会话与令牌

### 3.1 错误密码（C3）

- 调试面板 →「错误密码登录」→ SnackBar 显示 `10002 账号或密码不正确`（`07-wrong-password.png`），未出现 `DioException` 文案。

### 3.2 重启保持（C4）

- Mock 登录（小林）→ `adb shell am force-stop` → 重新启动 → 直接落 `/pets`（`17-restart-persistence.png`）。
- 依据 B 步 D1 的自描述 token（`mock-a.<userId>.<random>`）：新进程从安全存储读出 token 即可恢复身份，不依赖内存 MockStore。

### 3.3 无家庭守卫（C6）

- 调试面板「注册无家庭账号并登录」→ 注册成功 toast（`33-no-family-guard.png`）。
- 进程重启后落 FIG.03 `/family/setup`（`34-restart-family-setup.png`）。

### 3.4 静默刷新（C5，含缺陷 1）

- 修复前：强制过期后列表请求失败，toast `刷新失败：10003 登录状态已失效`，随后会话被清空（`11-silent-refresh.png`）。
- 修复后：同一操作 toast `静默刷新并通过重放拿到 2 只宠物`（`23-silent-refresh-fixed.png`）。
- 并发单飞：`test/contract/api_client_refresh_test.dart` 的「并发 3 个 401 只触发一次刷新（单飞）」用例断言 3 个请求全部重放成功、`MockControl.refreshCount == 1`、`onAuthLost` 未触发。
- 修复时的 logcat（`GET /pets → 401 10003 → 刷新 → 重放 → 200`）过程工件未留存，结论以回归测试为准。

---

## 4. AT-08 家庭动作（单机双账号）

| 子项 | 覆盖方式 | 结果 | 证据 |
|---|---|---|---|
| 移除成员（ADMIN 移除阿May） | UI + 契约测试（被移除者后续 20008） | 通过 | `25-remove-result.png`（原 `25-transfer-result.png`，内容为移除成功，已重命名） |
| 转让管理员 | UI + 契约测试（角色互换、双方保持登录） | 通过 | `20-transfer-dialog.png`（首次）、`24-transfer-dialog.png`（重试）、`35-transfer-dialog.png`（最终）、`36-transfer-success.png` |
| 退出（唯一管理员失败） | UI + 契约测试（`409 20004`） | 通过 | `26-leave-20004.png` |
| 退出（成员成功） | 契约测试：阿May `POST /families/leave → 204`，后续 `/pets`、`/families/current` 均返回 `20008` | 通过（未走 UI） | `test/contract/mock_contract_test.dart`「成员退出成功 204，后续请求返回 20008」 |
| 解散（取消） | UI | 通过 | `30-after-cancel.png` |
| 解散（名称不匹配） | UI + 契约测试（`422 20005`） | 通过 | `32-dissolve-20005.png`；`29-dissolve-dialog-2.png` 为第二次打开对话框（原 `29-dissolve-20005.png`，已重命名） |
| 解散（成功） | 契约测试：`POST dissolve {confirmName:"小院一家"} → 204`，后续受保护请求 `20007`；客户端 `20007 → onFamilyLost` 由拦截测试覆盖；UI 未走 | 有条件通过 | `test/contract/mock_contract_test.dart`、`test/contract/api_client_refresh_test.dart`「20007 触发 onFamilyLost 且保留会话令牌」 |

说明：本清单按 B 步 D3 采用**单机双账号**（同一 MockStore 内切换小林/阿May）；emulator-5556 未参与。解散成功的 UI 路径受中文输入限制（见 L1），其服务端语义与客户端分支均由测试覆盖。

---

## 5. 验收中发现并修复的缺陷

### 缺陷 1（P0）：Mock 模式下静默刷新永远失败

- **现象**：强制 access 过期后任意受保护请求触发刷新，刷新请求打到真实 `10.0.2.2:8080` 失败 → `10003` → 清会话（§3.4 修复前证据）。
- **根因**：`ApiClient` 的 `refreshDio` 是独立 Dio，未挂 `MockInterceptor`，刷新 POST 落入真实网络。
- **修复**：`refreshDio` 在 `useMock` 时同样挂 `MockInterceptor`（`lib/core/api_client.dart`）。
- **回归**：`test/contract/api_client_refresh_test.dart`（过期→刷新+重放、refresh 失效→`10003`+清会话+`onAuthLost`、并发 3×401 只刷新 1 次）。
- 修复时的 logcat 未留存，结论以回归测试为准。

### 缺陷 2（P0）：`GET /families/current` 反序列化崩溃

- **现象**：`type 'Null' is not a subtype of type 'String'`（`parseDateTime`），抛出后调试面板 `_busy` 卡死，家庭动作全失效。异常堆栈未留存，结论以回归测试为准。
- **根因**：两个条件叠加——`build.yaml` 的 `include_if_null: false` 使 Mock 报文省略值为 null 的 `dissolvedAt` 键；同时模型把该可空字段绑定到非空 `parseDateTime` 转换器，缺键时拿到 null 即抛 `type 'Null' is not a subtype of type 'String'`。只改 `build.yaml` 或只改解析器任一项都不足以修复。
- **修复**：新增 `parseDateTimeOrNull` / `parseDateOrNull` 转换器，`Family.inviteExpiresAt/dissolvedAt`、`Pet.birthDate` 改用可空解析并重新 codegen。
- **回归**：`test/contract/mock_contract_test.dart` 增加「接口响应可反序列化」组（真实 Mock 报文字段断言）。

### 缺陷 3（P1，阻断 AT-08 解散 UI）：对话框控制器提前释放导致红屏

- **现象**：解散对话框输入名称后点「确认解散」（键盘打开状态），整屏红屏。最终表现为框架断言 `framework.dart line 6286: '_dependents.isEmpty' is not true`（级联结果，非根因；红屏截图未留存）。
- **根因**：`showDialog` 的 Future 在 `Navigator.pop` 时完成，但路由退场动画仍在继续，期间 TextField 仍会重建；原实现在 `await showDialog` 返回后立刻 `controller.dispose()`，触发 `TextEditingController was used after being disposed`，继而级联到框架断言（已用最小 widget 测试复现到同一断言）。
- **修复**：抽出 `_DissolveDialog`（StatefulWidget），控制器由 `State.dispose()` 释放，随路由销毁而非随 pop 释放（`lib/features/debug/debug_page.dart`）。
- **回归**：`test/widgets/dissolve_dialog_test.dart`（确认返回输入值 / 取消返回 null，退场期间无异常）。

### 复审加固（C-R2）：调试面板异常不再锁死

- `_run` 增加 `try/catch/finally`：动作抛任意异常时 toast `操作异常：<error>`，`_busy` 必定复位，后续动作仍可点（`lib/features/debug/debug_page.dart`）。
- 回归：`test/widgets/debug_action_test.dart`（注入抛异常的 `AuthRepository`，断言「操作异常」toast 且下一个动作 `onTap` 恢复非空）。
- 缺陷 2 的解析器根因已修，壳层兜底保证同类异常不会再锁死面板。

### 质量门（复审修订后）

- `flutter analyze`：0 error / 0 warning / 15 info（13 条 B 期既有提示 + 2 条 C 期测试文件的同类提示；维持既有决策）。
- `flutter test`：33 项全部通过。分布：契约 23（B 期 20 + 缺陷 2 反序列化 2 + C-R1 退出成功 1）、刷新/拦截 6（缺陷 1 × 2 + C-R3 单飞 1 + C-R8 分支 × 3）、对话框 2、调试面板异常 1、骨架 1。复审期间新增 6 项（C-R1/C-R2/C-R3 各 1、C-R8 × 3）。

---

## 6. 偏差与限制

| # | 项 | 说明 | 影响 |
|---|---|---|---|
| L1 | 解散成功路径未在 UI 验证 | `adb shell input text` 不支持中文，无法输入「小院一家」；未安装第三方输入法 | 服务端语义（204 + 后续 20007）由契约测试覆盖；客户端 20007→清家庭由拦截测试覆盖；建议后续人工用真实键盘补一次 |
| L2 | uiautomator 读不到 Flutter 语义 | 未开启 semantics，改用截图 + PIL 拼图核对 | 路由核对以图为准 |
| L3 | 单机双账号 | 按 D3 决策；两账号共享同一 MockStore | 跨设备令牌互斥类场景未覆盖（本期无此需求） |
| L4 | emulator-5556 未使用 | 同 L3 | 无 |
| L5 | 仅 Android debug 构建 | 按既定约束（不签名、不出 release、仅 Android） | iOS 与 release 行为未验 |
| L6 | 调试面板依赖触屏坐标 | 偶发首击不生效，重试即可；属 adb 驱动方式限制，非应用缺陷 | 无 |
| L7 | 缺陷过程工件未留存 | 缺陷 1 的 logcat、缺陷 2 的异常堆栈、缺陷 3 的红屏截图均未归档 | 三条结论均以可复跑的回归测试为准 |

---

## 7. 证据索引（`.acceptance/c/`）

- **冷启动/登录**：`01-cold-start.png`、`06-fig01-loggedout.png`、`07-wrong-password.png`、`09-fig02-register.png`、`18-fresh-login.png`、`21-relaunch-login.png`、`22-login-fixed.png`
- **调试面板与路由**：`02-debug-top.png`、`03-debug-routes-a.png`、`04-debug-routes-top.png`、`05-debug-routes-1-4.png`、`08-back-to-debug.png`、`10-debug-login-admin.png`、`12-routes-map-a.png`、`13-relogin-map.png`、`14-routes-map-b.png`、`15-routes-map-c.png`、`16-routes-map-d.png`、`fig03～fig32.png`、`sheet-1/2/3.png`、`check-fig06-center.png`
- **会话/令牌**：`11-silent-refresh.png`（修复前）、`17-restart-persistence.png`、`23-silent-refresh-fixed.png`
- **家庭动作**：`19-family-start.png`、`20-transfer-dialog.png`（首次）、`24-transfer-dialog.png`（重试）、`35-transfer-dialog.png`（最终）、`36-transfer-success.png`、`25-remove-result.png`（原 `25-transfer-result.png`，内容为移除成功，已重命名）、`26-leave-20004.png`、`27-dissolve-pos.png`、`28-dissolve-dialog.png`、`29-dissolve-dialog-2.png`（原 `29-dissolve-20005.png`，内容为第二次打开对话框，已重命名）、`30-after-cancel.png`、`31-typed.png`、`32-dissolve-20005.png`（20005 证据以此为准）
- **无家庭守卫**：`33-no-family-guard.png`、`34-restart-family-setup.png`

> 缺陷 1 的 logcat、缺陷 2 的异常堆栈、缺陷 3 的红屏均未归档（L7）；对应结论以 `test/contract/api_client_refresh_test.dart`、`test/contract/mock_contract_test.dart`、`test/widgets/dissolve_dialog_test.dart` 的回归为准。证据目录共 71 个文件（含 `ui.xml`）。

---

## 8. 结论与待确认

1. C 步验收清单已全部执行；3 个缺陷均已修复并有回归测试。按 `step-c-revision-report.md` 复审后，AT-08 的「退出成功」与 403 拦截分支补齐测试，`flutter test` 33 项全部通过；设备上关键动作（静默刷新、20005、转让、无家庭守卫）复验通过。
2. 唯一未走 UI 的路径是「解散成功」，原因是 adb 无法输入中文；其服务端语义（204 + 20007）与客户端 `20007 → onFamilyLost` 分支均已由测试覆盖，UI 侧仅剩人工按键复核，作为遗留项登记（L1）。
3. 下一步（B 步报告 **§10** 所列）尚未开始：正式页面（FIG.04 起）实现、识别支线（V1 延期，暂不引入 `tflite_flutter`，B §8 D9）、后端联调均未触碰。等你确认后再进入下一步。

---

## 9. 复审修订记录（2026-12-02）

| 编号 | 处理结果 |
|---|---|
| C-R1 | 新增契约测试「成员退出成功 204，后续请求返回 20008」 |
| C-R2 | `_run` 改为 `try/catch/finally`（异常转「操作异常」toast，`_busy` 必复位）；新增 `test/widgets/debug_action_test.dart` |
| C-R3 | 新增「并发 3 个 401 只触发一次刷新（单飞）」用例；`MockControl` 增加测试用 `refreshCount` 与固定延迟 |
| C-R4 | C7 改为「有条件通过」；§4 按子项列出覆盖方式 |
| C-R5 | §5 说明 27 = 20（B 期契约）+ 6（C 期修复回归）+ 1（骨架）；复审后总数 33 |
| C-R6 | `25-transfer-result.png → 25-remove-result.png`、`29-dissolve-20005.png → 29-dissolve-dialog-2.png`；20/24/35 与 12–16 按真实文件名逐个列出 |
| C-R7 | FIG.03 登录态改为「需登录；无家庭时可达；未登录跳 /login；有家庭跳 /pets」 |
| C-R8 | 新增 `10004`、`20007`、`20008` 客户端拦截测试各 1 项 |
| C-R9 | 契约升到 V1.3.1：20008 的 HTTP 状态统一为「404/403 均可」，客户端按 `code` 判断 |
| C-R10 | 报告头部补验收基线；C1/C4 补前置状态（`pm clear` / 已登录） |
| C-R11 | 缺陷 2 根因改为「省略 null 键 + 可空字段绑非空转换器」；缺陷 3 改为「Future 在 pop 时完成，退场动画期间控制器仍被使用」 |
| C-R12 | §8.3 改引 B 步报告 §10；识别支线按 D9 记为 V1 延期 |
| C-R13 | L7 登记过程工件未留存，相关结论以回归测试为准 |

