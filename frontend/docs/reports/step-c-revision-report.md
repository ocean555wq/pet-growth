# C 步（模拟器验收）报告复审与修改报告

| 项 | 内容 |
|---|---|
| 复审对象 | `docs/reports/step-c-acceptance-report.md`（2026-12-02） |
| 复审日期 | 2026-12-02 |
| 复审方式 | 逐条核对报告声明 → 读代码与测试 → 重跑 `flutter analyze` / `flutter test` → 抽查 `.acceptance/c/` 截图内容 |
| 复审结论 | **验收主体成立**：3 个缺陷的修复真实存在，27 项测试实跑通过，14 条 analyze 均为 info。但报告有 **3 个 P1 缺口**（退出成功未验收、调试面板异常仍会锁死、单飞未验证）、**5 个 P2 口径/证据问题**、**5 个 P3 小偏差**；另有 1 处契约与 Mock 的 20008 状态码不一致。 |
| 本报告口径 | 只提出修改建议，**未改任何代码、测试或截图**；凡涉及取舍处直接给推荐决策，集中在 §0.1。 |

---

## 0. 问题摘要

| 编号 | 级别 | 类型 | 问题 | 推荐处理 |
|---|---|---|---|---|
| **C-R1** | **P1** | 验收缺口 | 「退出家庭」成功路径完全未验收：UI 只测了唯一管理员 `20004`，契约测试也只有 `20004` | 补“成员退出 204 → 后续 20008”契约测试（UI 可选） |
| **C-R2** | **P1** | 代码健壮性 | 调试面板 `_run` 无 `try/finally`；缺陷 2 只修了触发异常，任意异常仍会把 `_busy` 永久锁死 | `try/catch/finally` + 一次异常回归 |
| **C-R3** | **P1** | 声明过度 | C5 写“静默**单飞**刷新”，但只发了一个请求，测试也没有并发用例 | 补并发 401 测试，或把 C5 口径改为“单请求刷新重放” |
| **C-R4** | **P2** | 验收结论 | C7 标“通过”，但「解散成功」只验证了服务端 204+20007，未验证客户端 `20007 → 清家庭 → /setup` | 改为“有条件通过”，按子项列覆盖方式 |
| **C-R5** | **P2** | 计数口径 | 27 = 20（B 期契约）+ 6（C 期新增）+ 1（骨架）；报告写“新增 4 项”，漏了缺陷 2 的 2 个反序列化用例 | 改为“新增 6 项：缺陷1×2、缺陷2×2、缺陷3×2” |
| **C-R6** | **P2** | 证据可追溯 | `25-transfer-result.png` 实际是移除结果；`29-dissolve-20005.png` 实际是对话框；20/24/35 三次转让对话框未说明；`12～16-routes-map-*` 与实际文件名不符 | 重命名 + 证据映射表 |
| **C-R7** | **P2** | 事实错误 | §2 表 FIG.03 写“未登录可达”，实际未登录访问 `/family/setup` 会被守卫踢到 `/login` | 改为“需登录；无家庭时可达” |
| **C-R8** | **P2** | 覆盖缺口 | B-R8 的 `10004 / 20007 / 20008` 客户端拦截已实现，但没有任何测试 | 在 `api_client_refresh_test.dart` 补 3 个用例 |
| **C-R9** | **P3** | 契约一致性 | Mock 对 `20008` 一律返回 404；契约 V1.3 要求 `/families/current` 用 404、其余受保护接口用 403 | 契约改为“404/403 均可，按 code 判断”（推荐） |
| **C-R10** | **P3** | 可复现性 | 未记录验收基线（契约 V1.3、B 报告 §8）、`USE_MOCK` 参数、冷启动前置状态 | 报告补基线行和前置条件 |
| **C-R11** | **P3** | 根因表述 | 缺陷 3“showDialog 返回即视为路由已结束”不准确；缺陷 2 根因只写 `include_if_null`，漏了“可空字段绑定非空转换器” | 按 §4 改写 |
| **C-R12** | **P3** | 文档引用 | §8.3 引“B 步报告 §9”，但 §9 是“进入 C 步前待确认”，下一步在 §10；且“识别支线（tflite_flutter）”与 D9 冲突 | 改引 §10，按 D9 措辞 |
| **C-R13** | **P3** | 工件缺失 | 缺陷 1 的 logcat、缺陷 2 的堆栈、缺陷 3 的红屏均无证据文件，报告却直接引用 | 补日志/截图，或注明“过程未留存，以回归测试为准” |

### 0.1 重要决策清单（推荐值，需你确认）

| # | 决策 | 推荐值 | 影响的项 | 若否决的替代 |
|---|---|---|---|---|
| D1 | 退出成功怎么验 | **契约测试必加**（成员退出 204 → `/pets` 返回 20008）；UI 可选 | C-R1、AT-08 | 登录阿May 点“退出家庭”→ 落 `/family/setup` |
| D2 | 调试面板异常处理 | **`try/catch/finally`**，异常转 toast，`_busy` 必然复位 | C-R2 | 保持现状，只标注“调试页临时，异常会锁死” |
| D3 | 单飞怎么证明 | **补并发 3 请求测试**，断言只刷新 1 次 | C-R3 | 改 C5 口径为“单请求刷新 + 重放” |
| D4 | C7 结论 | **“有条件通过”**：5 项 UI 验证 + 1 项契约替代 | C-R4 | 保持“通过”，但在表内逐项标注替代方式 |
| D5 | 证据怎么整理 | 重命名 + 每次重试标注 + 补日志/红屏（或声明未留存） | C-R6、C-R13 | 只加一张“文件名 → 内容”对照表 |
| D6 | 20008 的 HTTP 状态 | **契约改为“404/403 均可，客户端按 code 判断”** | C-R9 | Mock 按路径区分 403/404（改动更大） |
| D7 | 验收基线 | 报告增加“契约 V1.3、B 报告 §8、USE_MOCK=true（默认）”；C1/C4 标注前置状态 | C-R10 | 仅在附录补一段说明 |
| D8 | 文档引用与识别支线 | §8.3 改引 B 报告 §10；识别支线写“V1 延期，不引入 tflite_flutter（D9）” | C-R12 | 删除“识别支线”四个字 |

---

## 1. 复核属实的项

以下声明经复跑或读代码核对，**成立**：

| 声明 | 复核结果 |
|---|---|
| `flutter test` 27 项全通过 | 实跑 `+27: All tests passed!`；文件分布：契约 22、刷新 2、对话框 2、骨架 1 |
| `flutter analyze` 0 error / 0 warning / 14 info | 实跑 `14 issues found`，全部为 `material.dart` 弃用提示 |
| 缺陷 1：`refreshDio` 未挂 Mock | 已修：`api_client.dart:47` 的 `_createRefreshDio` 在 `useMock` 时挂 `MockInterceptor`；`_performRefresh` 手动解析信封，不依赖 Unwrap |
| 缺陷 2：可空时间字段反序列化崩溃 | 已修：`parseDateTimeOrNull` / `parseDateOrNull` 已加入 `json_converters.dart`；`family.g.dart:14/16`、`pet.g.dart:15` 使用可空解析 |
| 缺陷 3：对话框控制器提前释放 | 已修：`_DissolveDialog` 由 State 持有并在 `State.dispose()` 释放（`debug_page.dart:264` 起）；2 个 widget 测试存在 |
| D1 自描述 token | 已实现：`mock_a/mock_r` 前缀 + userId + 随机串（`mock_store.dart:505` 起）；`_revoked` 拦截 |
| D2 家庭级不吊销 | 已实现：移除/转让/退出/解散均不再调用 `_revokeTokens`（`mock_store.dart:611`–`687`），契约已更新到 V1.3（`api-contract.md:862`） |
| B-R1 照片 ID | 已修：`_nextPhotoId = 9049`，`_seed()` 末尾按最大值同步（`mock_store.dart:1729`） |
| B-R7 上传校验 | 已修：10 MB + 扩展名白名单，随机失败已移到校验之后（`mock_store.dart:1000`–`1012`） |
| B-R10.2 排序 | 已实现：`_sortSpec` 解析 `字段,asc/desc`（`mock_store.dart:1509`），三个列表均应用 |
| B-R10.3 `myRole` | 已实现：`Family.myRole` 可空字段（`family.dart:14`） |
| B-R10.6 refresh 停用校验 | 已实现：`_refresh` 中 `status == 0 → 10004`（`mock_store.dart:407`） |
| B-R8 403 分支 | 已实现：`api_interceptors.dart:166`–`173` 处理 `10004`、`20007/20008`，`onFamilyLost` 已接线 |
| HTTP 状态映射 | `20004→409`、`20005→422`、`20007→403`，与报告 §4 一致（`mock_store.dart:1426`–`1452`） |
| 证据目录 | `.acceptance/c/` 共 71 个文件，报告引用的截图基本都存在；抽查 25/29/31/36 内容与用例对应（但命名有误，见 §3） |
| 路由守卫 | 无 token → `/login`；无家庭 → `/family/setup`；有家庭访问 `/login`、`/register`、`/family/setup` → `/pets`；`/debug` 恒可达（`router.dart:183`–`198`） |

---

## 2. 必须处理的问题（P1）

### C-R1（P1）退出家庭成功路径未验收

**证据**

- C7 表只列出了「唯一管理员退出 → 409 20004」。
- `test/contract/mock_contract_test.dart` 中只有同一失败路径（`:256`），全仓库没有“成员退出成功”的断言。
- 调试面板虽然有 `_leaveFamily`，但报告没有对应的 UI 记录或截图。
- B 步 §9 第 2 条明确要求执行“移除、转让、**退出**、解散”。

**后果**

AT-08 的“退出家庭”只验证了“不让唯一管理员退出”，没有验证“普通成员退出后 204 + 后续 20008 + 跳 setup”。报告结论“AT-08 通过”缺一角。

**推荐修复（D1）**

契约测试增加：

```dart
test('成员退出成功 204，后续请求返回 20008', () {
  final member = login('13900002222', 'abc12345');   // 阿May，MEMBER
  final leave = call('POST', '/api/v1/families/leave', token: member.access);
  expect(leave.status, 204);
  expect(code(call('GET', '/api/v1/pets', token: member.access)), 20008);
});
```

UI 可选补一条：登录阿May → 调试面板「退出家庭」→ 落 `/family/setup`（`35-transfer-success.png` 已有阿May 登录态，可复用流程）。

---

### C-R2（P1）调试面板 `_run` 仍会因任意异常永久锁死

**证据**

`debug_page.dart:26`–`33`：

```dart
Future<void> _run(Future<String> Function() action) async {
  if (_busy) return;
  setState(() => _busy = true);
  final text = await action();      // 抛异常时下面两行不执行
  if (!mounted) return;
  setState(() => _busy = false);
  _toast(text);
}
```

缺陷 2 的根因是 `Family.fromJson` 抛异常，修复只改了解析器；`_run` 本身没有 `try/finally`。任何后续异常（网络、序列化、空指针）都会重现“所有动作点不动”的现象。

**推荐修复（D2）**

```dart
Future<void> _run(Future<String> Function() action) async {
  if (_busy) return;
  setState(() => _busy = true);
  String text;
  try {
    text = await action();
  } catch (error) {
    text = '操作异常：$error';
  } finally {
    if (mounted) setState(() => _busy = false);
  }
  if (mounted) _toast(text);
}
```

建议再加一个最小回归：让 `action` 抛出异常，断言按钮恢复可点且出现“操作异常” toast（可把 `_run` 抽成可测函数，或在调试页加一个“模拟异常”按钮，仅测试构建使用）。

---

### C-R3（P1）“单飞刷新”没有被验证

**证据**

- C5 标题写“静默**单飞**刷新 + 重放”。
- 调试面板 `_testSilentRefresh` 只调用一次 `petRepository.list()`。
- `test/contract/api_client_refresh_test.dart` 只有“单个请求成功刷新”和“刷新失败清会话”两个用例，没有并发请求，也没有断言刷新次数。

**后果**

“并发多个 401 只允许一个刷新在飞”是契约 §2.5 的硬要求，目前既没有 UI 证据也没有测试证据，属于声明过度。

**推荐修复（D3）**

在 `api_client_refresh_test.dart` 增加并发用例：`MockControl.expireAccessOnce()` 后 `Future.wait` 同时发 3 个 `GET /pets`，断言 3 个都成功且刷新只发生 1 次。若不想改 Mock 计数，可给 `MockControl` 增加一个测试用 `refreshCount` 计数器（仅测试可见）。

若时间不允许，至少把 C5 改为“**单请求**静默刷新 + 重放”，并在报告中注明“并发单飞尚未验证”。

---

## 3. P2 问题：结论、计数与证据

### C-R4（P2）C7 应为“有条件通过”

「解散成功」在 UI 上没跑（L1 已说明），契约测试只验证了 Mock 的 204 和 20007，**没有验证客户端收到 20007 后清家庭缓存并跳 `/family/setup`**。而 C6 的 `/family/setup` 跳转是通过“无家庭重启”验证的，不是通过 20007 拦截器验证的。

**改为**

| 子项 | 覆盖方式 | 结论 |
|---|---|---|
| 移除 | UI + 契约测试（20008） | 通过 |
| 转让 | UI + 契约测试（角色互换、保持登录） | 通过 |
| 退出（失败） | UI + 契约测试（20004） | 通过 |
| 退出（成功） | **未覆盖** | 补 C-R1 |
| 解散（取消/名称不匹配） | UI | 通过 |
| 解散（成功） | 契约测试（204+20007）；客户端跳转未验 | 有条件通过 |

### C-R5（P2）27 项的来源写错

实测分布：`mock_contract_test.dart` 22 项、`api_client_refresh_test.dart` 2 项、`dissolve_dialog_test.dart` 2 项、`widget_test.dart` 1 项。

B 报告 §8 记录契约测试为 **20 项**；C 期新增 6 项：缺陷 1 的刷新测试 2 项、缺陷 2 的“接口响应可反序列化”组 2 项、缺陷 3 的对话框测试 2 项。20 + 6 + 1 = 27。

**报告改为**：

> `flutter test` 27 项全部通过：契约 22（B 期 20 + 缺陷 2 反序列化 2）、刷新回归 2、对话框回归 2、骨架 1。

（B 报告里的“20 个用例”是 B 期快照，不必改；但 C 报告不能用“新增 4 项”去解释 27。）

### C-R6（P2）证据命名与索引错误

已抽查确认：

| 文件 | 实际内容 | 报告中的用法 | 建议 |
|---|---|---|---|
| `25-transfer-result.png` | 移除成功的 toast（“已移除 阿May…”） | 被当作移除证据（内容对，名字错） | 重命名为 `25-remove-result.png`，或加映射表 |
| `29-dissolve-20005.png` | 解散对话框（无键盘） | 被列为 20005 证据 | 重命名为 `29-dissolve-dialog-2.png`；20005 统一用 `32` |
| `20/24/35-transfer-dialog.png` | 三次转让对话框 | §7 写成 `24/35-transfer-dialog.png` | 标明“20 首次、24 重试、35 最终”，或只保留最终证据 |
| `12-routes-map-a`、`13-relogin-map`、`14/15/16-routes-map-b/c/d` | 路由截图 | §7 写成 `12～16-routes-map-*.png` | 按真实文件名逐个列出 |

### C-R7（P2）FIG.03 登录态写错

§2 表 FIG.03 写“未登录可达”，但 `router.dart:187`–`190` 明确：无 token 时只有 `/login`、`/register` 是公开路由，访问 `/family/setup` 会跳登录。

**改为**：

> FIG.03 `/family/setup`：**需登录；无家庭时可达**；未登录访问跳 `/login`；有家庭访问跳 `/pets`。

这条也与 C6 的“无 token → /login”自相矛盾，属于必须修正的事实错误。

### C-R8（P2）10004 / 20007 / 20008 拦截没有测试

B-R8 已在 `api_interceptors.dart:166`–`173` 实现，但：

- `api_client_refresh_test.dart` 只覆盖 401；
- 契约测试直接驱动 `MockStore`，不经过 `ApiClient`；
- C 步 UI 的解散动作是手动 `updateFamily(null)`，没有走 20007 拦截器。

**推荐补 3 个测试**（可直接加在 `api_client_refresh_test.dart`）：

1. 接口返回 `10004` → 清 secure storage，`onAuthLost` 被调用；
2. 接口返回 `403 20007` → `onFamilyLost` 被调用，会话 token 保留；
3. 接口返回 `20008`（404 或 403）→ `onFamilyLost` 被调用。

---

## 4. P3 问题：契约、基线与表述

### C-R9（P3）20008 的 HTTP 状态不一致

- 契约 §2.5/§9：`/families/current` 用 404，其余受保护接口**可用 403**；表里写“其余返回 403”。
- Mock：`_statusFor(noFamily)` 统一返回 404（`mock_store.dart:1447`），所有业务入口都是 `_fail(noFamily)`。
- 客户端按 `code` 判断（`api_interceptors.dart:172`），功能不受影响。

**推荐（D6）**：把契约 §2.5 的说明改成“20008 的 HTTP 状态可为 404 或 403，客户端**必须按 code 判断**”，与 Mock 和客户端现状一致；不改 Mock。

### C-R10（P3）验收基线与前置条件未记录

报告只写“step-b-revision-report 通过后的工程”，但没有记录：

- 契约已更新到 **V1.3**（2026-12-02）；
- B 报告 §8 的 D1–D12 返工已完成；
- 运行参数为默认 `USE_MOCK=true`、`API_BASE=http://10.0.2.2:8080`；
- C1（冷启动落 `/login`）需要“清除应用数据或已登出”的前置状态；C4 需要“已登录”的前置状态。

建议在报告头部加一行“基线”，并在 C1/C4 的证据说明里写清 `adb shell pm clear` 或登出操作。

### C-R11（P3）两处根因表述不准确

- 缺陷 3：“showDialog 返回即视为路由已结束”——**不准确**。`showDialog` 的 Future 在 `Navigator.pop` 时完成，但路由退场动画还在继续，TextField 仍会重建；应写成“Future 在 pop 时完成，退场动画期间仍持有控制器”。
- 缺陷 2：只写 `include_if_null: false`——**不完整**。需要同时满足“Mock 序列化省略 null 键”和“可空字段绑定了非空 `parseDateTime` 转换器”两个条件；建议按这条写，避免读者误以为改 `build.yaml` 就能修。

另外 `_dependents.isEmpty` 是级联后的框架断言，不宜直接当作根因；写成“最终表现为该断言”更稳妥。

### C-R12（P3）§8.3 引用错误、与 D9 冲突

- “B 步报告 §9 所列” → B 报告 §9 是“进入 C 步前待确认”，下一步在 **§10**。
- “识别支线（`tflite_flutter`）” → B 报告 §8 的 D9 已决定 **V1 不引入** `tflite_flutter`；应写“识别支线 V1 延期，暂不引入依赖”。

### C-R13（P3）缺陷过程证据缺失

- 缺陷 1 声称“logcat 可见 `GET /pets → 401 → 刷新 → 重放 → 200`”，但 `.acceptance/c/` 没有日志文件；
- 缺陷 2 的异常堆栈未留存；
- 缺陷 3 的红屏未截图（`31-typed.png` 只拍到键盘打开、尚未点击确认）。

建议补 `logcat-refresh.txt`、`crash-family-current.txt`、`redscreen-dissolve.png`，或明确写“过程未留存，结论以回归测试为准”。

---

## 5. 报告文本修改清单

| 位置 | 原文/现状 | 改为 |
|---|---|---|
| 头部 | 验收对象只有“B 修订报告通过后的工程” | 增加基线行：契约 V1.3、B §8 D1–D12 已落地、`USE_MOCK=true`（默认） |
| §1 C5 | “静默单飞刷新 + 重放” | 按 D3 决定：补并发测试，或改为“单请求静默刷新 + 重放（并发单飞未验）” |
| §1 C7 | “通过（解散成功路径见 §6 说明）” | “有条件通过：5 项 UI + 解散成功契约替代；退出成功待补” |
| §2 FIG.03 | “未登录可达；无家庭登录态重启落点” | “需登录；无家庭时可达；未登录跳 /login；有家庭跳 /pets” |
| §3.4 | “logcat 可见 …” | 注明日志工件位置，或删去“可见”改为“回归测试覆盖” |
| §5 缺陷2 | “build.yaml 的 include_if_null … 模型按非空解析” | “`include_if_null:false` 省略 null 键 + 可空字段绑定非空 `parseDateTime` 转换器” |
| §5 缺陷3 | “showDialog 返回即视为路由已结束” | “Future 在 pop 时完成，退场动画期间控制器仍被使用” |
| §5 质量门 | “新增 4 项回归” | “新增 6 项：缺陷1×2、缺陷2×2、缺陷3×2；总数 20+6+1=27” |
| §4 移除行 | `25-transfer-result.png` | `25-remove-result.png`（重命名）或加映射 |
| §7 家庭动作 | `24/35-transfer-dialog.png` | 分开列：20/24/35 三次尝试；最终证据用 35 |
| §7 家庭动作 | `29-dissolve-20005.png` | 改为 `29-dissolve-dialog-2.png`；20005 用 32 |
| §7 路由 | `12～16-routes-map-*.png` | 按真实文件名列出 12/13/14/15/16 |
| §8.3 | “B 步报告 §9 所列” | “B 步报告 §10（下一步）” |
| §8.3 | “识别支线（tflite_flutter）” | “识别支线 V1 延期，暂不引入 tflite_flutter（B §8 D9）” |

---

## 6. 返工顺序

1. **C-R2**：给 `_run` 加 `try/catch/finally`（阻断类问题，1 处）。
2. **C-R1**：补“成员退出成功 204 → 20008”契约测试；可选补 UI。
3. **C-R8**：补 `10004 / 20007 / 20008` 的客户端拦截测试。
4. **C-R3**：补并发 401 单飞测试；否则改 C5 口径。
5. **C-R5 / C-R7 / C-R6 / C-R12**：修订报告文本与证据索引。
6. **C-R9**：契约 §2.5/§9 的 20008 状态说明按 D6 修订。
7. **C-R10 / C-R11 / C-R13**：补基线、前置条件、根因措辞、过程工件。
8. 重跑 `flutter analyze` 与 `flutter test`，把结果更新到报告。

---

## 7. 复核命令与实测结果

```bash
export PATH="/d/flutter/bin:$PATH"
cd /d/dev/pet_growth_app

flutter analyze
# 14 issues found. (0 error / 0 warning，全部为 material.dart 弃用 info)

flutter test
# +27: All tests passed!

# 测试分布
grep -cE "^\s*(test|testWidgets)\(" test/contract/mock_contract_test.dart       # 22
grep -cE "^\s*(test|testWidgets)\(" test/contract/api_client_refresh_test.dart  # 2
grep -cE "^\s*(test|testWidgets)\(" test/widgets/dissolve_dialog_test.dart      # 2
grep -cE "^\s*(test|testWidgets)\(" test/widget_test.dart                        # 1

# 证据文件
ls .acceptance/c | wc -l   # 71
```

---

## 8. 结论

C 步验收报告的**主体结论可信**：3 个缺陷修复真实、27 项测试实跑通过、证据目录完整。报告需要修正的重点不是“验收没做”，而是**结论口径与证据链**：

- 先把 C-R2（异常锁死）和 C-R1（退出成功）补上，AT-08 才算完整；
- C5 的“单飞”要么补并发测试，要么降级措辞；
- C7 改为“有条件通过”，C-R5/C-R6/C-R7 修正事实与证据；
- 20008 的状态码按 D6 统一口径。

上述修改完成后，这份报告可以作为 C 步的正式验收基线。
