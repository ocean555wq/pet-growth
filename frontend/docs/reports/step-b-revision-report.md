# B 步（Flutter 工程骨架）报告复审与修改报告

| 项 | 内容 |
|---|---|
| 复审对象 | `docs/reports/step-b-skeleton-report.md`（2026-12-02） |
| 复审日期 | 2026-12-02 |
| 复审方式 | 逐条核对报告声明 → 读实现与契约 → 重跑 `flutter analyze` / `flutter test` → 解包 APK 核对 ABI → 读 pub 缓存核对第三方包行为 |
| 复审结论 | **骨架可用，报告的主要结论属实；但有 2 项必须先处理（1 个实现缺陷、1 个会让 C 步验收误判），另有 1 处事实错误、1 个不可复现的验证缺口和 6 项契约/文档级偏差。** |
| 本报告口径 | 所有修改建议均写在正文；凡涉及取舍的地方已直接给出**推荐决策**（不再留开放式选项），需要你最终确认的决策集中在 §0.1。 |

---

## 0. 问题摘要

| 编号 | 级别 | 类型 | 问题 | 推荐处理 |
|---|---|---|---|---|
| **B-R1** | **P0** | 实现缺陷 | Mock 新增照片 ID 从 9046 起，与种子照片 9046–9048 冲突 | 改 1 行 + 加回归测试 |
| **B-R2** | **P1** | 声明不成立 | “Mock 登录重启保持并落 /pets”实际不成立，重启后会被 401 踢回登录 | **采用方案 A：自描述 Mock token**（§2） |
| **B-R3** | **P1** | 报告事实错误 | “账号不存在 10001 语义一致”写错；10001 是“账号已注册” | 改写该句 |
| **B-R4** | **P1** | 可验证性 | “临时脚本已删除 + 全部符合预期”不可复现；且 Mock 当前不可独立测试 | **加 `forTest`/`resetForTest` + 提交 `test/contract/mock_contract_test.dart`** |
| **B-R5** | **P2** | 报告口径 | 23 个路径常量被写成“全部端点”，实际是 30 个方法端点 | 改写清单 |
| **B-R6** | **P2** | 报告口径 | “7 组模型（Appendix A）”与 8 个实体不对应 | 改为“7 个模型文件 / 18 个类” |
| **B-R7** | **P2** | Mock 保真度 | 上传未校验 10 MB / MIME / 解码，与契约 §6.2 的要求有差距 | **补 10 MB + 扩展名白名单，不做解码；报告写明**（§3） |
| **B-R8** | **P2** | 客户端缺口 | 契约 §2.5 的 `403 20007` / `403 10004` 处理未实现，只做了 401 | **先补 `10004`；`20007` 随 D2 一起补**（§5） |
| **B-R9** | **P3** | 契约风险 | 转让/解散后令牌立即失效，与“重新拉取 current”“跳 setup”矛盾 | **契约 V1.3：令牌只随账号级变化失效，家庭级变化不再 bump tv**（§6） |
| **B-R10** | **P3** | 小偏差 | sort 方向未应用、样本删除错误码、`myRole` 丢失、缺 `tflite_flutter`、上传 contentType、refresh 未校验停用 | **10.1/10.2/10.3/10.6 直接修；10.4/10.5 登记/修正口径**（§7） |
| **B-R11** | **P1** | 验收方案 | 双模拟器在内存 Mock 下互不相通，“双账号联调”不成立 | **C 步改单机双账号**（共享 Mock 服务仅作备用） |
| **B-R12** | **P2** | 验收缺口 | AT-08 的移除/转让/退出/解散没有 UI 或调试入口 | **调试面板补 4 个动作**（不推迟 AT-08） |

### 0.1 重要决策清单（推荐值，需你确认）

| # | 决策 | 推荐值 | 影响的项 | 若否决的替代 |
|---|---|---|---|---|
| D1 | Mock 登录能否跨进程保持 | **能**：token 自描述，重启后从 token 恢复身份 | B-R2、C 步验收第 3 条 | 接受“重启回登录页”，改验收口径 |
| D2 | 契约 V1.3 令牌失效范围 | **只有账号级变化 bump tv**（改密/停用/强制下线/登出）；角色变更、移除、退出、解散不再 bump | B-R9、AT-08、§2.5 的 403 分支 | 转让响应直接下发调用者新 token（只解决调用者） |
| D3 | C 步双设备联调方式 | **单机双账号**切换（同一 MockStore） | B-R11、§8.2 验收计划 | 本地共享 Mock HTTP 服务，两设备连 `10.0.2.2` |
| D4 | AT-08 操作入口 | **调试面板补 4 个动作**：移除、转让、退出、解散 | B-R12、C 步验收 | 推迟 AT-08 到 FIG.06–10 页面完成 |
| D5 | Mock 可测试性改造 | `MockStore.forTest({seed})` + `resetForTest()` + `MockControl.resetForTest()`，提交契约测试文件 | B-R4 | 保留临时脚本，不可复跑（不推荐） |
| D6 | 样本不存在时的错误码 | **不新增错误码**：删除接口对“不可见/不存在”一律幂等 `204`，且不删除 | B-R10.1 | 契约新增 `50005 样本不存在` |
| D7 | 上传校验做到什么程度 | **10 MB + 扩展名白名单**；不做真实解码，报告写明 | B-R7 | 只做 10% 随机失败（现状，验收不通过） |
| D8 | 403 分支实现节奏 | **`10004` 立即补**；`20007` 随 D2 一起补（D2 通过后它才可达） | B-R8、§2.5 | 两个都等契约 V1.3（C 步前仍要补） |
| D9 | 识别支线是否本步引入 | **不引入 `tflite_flutter`**，在偏差表登记“V1 延期” | B-R10.4 | 现在加依赖但无模型，APK 只增体积 |
| D10 | 列表 sort 方向 | **实现 `字段,asc\|desc`**，不再只校验不应用 | B-R10.2 | 文档注明“仅支持默认降序” |
| D11 | 创建家庭后的 `myRole` | **`Family` 增加可空 `myRole` 字段**并解析 | B-R10.3 | 创建成功后固定再调 `/families/current` |
| D12 | 上传 `contentType` | **不改代码**：Dio 5.11 已按文件扩展名推断，仅无扩展名时回退 `octet-stream`；报告修正口径即可 | B-R10.5 | 上传页显式传 `MediaType`（更稳，可选） |

---

## 1. 复核属实的项

以下报告声明经过复跑或逐文件核对，**成立**：

| 声明 | 复核结果 |
|---|---|
| 契约 V1.2 未做任何修改 | 与工作区 `api-contract-v1.0.md` 逐字节一致（848 行，`diff` 无差异） |
| `flutter analyze` 0 error / 0 warning、13 条 info | 实测 `13 issues found`，全部为 `package:flutter/material.dart` 弃用提示 |
| `flutter test` 通过 | 实测 `All tests passed!`（1 个测试） |
| `assembleDebug` 成功、154 MB、3 种 ABI | APK 存在（154 MB），`lib/arm64-v8a`、`lib/armeabi-v7a`、`lib/x86_64` 齐全 |
| 33 条 GoRoute = 32 FIG + `/debug` | 逐条计数一致；`debug_page.dart` 也正好列出 32 条 |
| 设计图 32 张 | `designs/FIG-01.png` ～ `FIG-32.png` 齐全 |
| `ErrorCode` 覆盖契约 §9 全量 23 个业务码 | 逐一对照一致，且每个码都有中文文案 |
| `ApiPath` 覆盖契约 §2–§8 | 30 个方法端点全部有对应常量/构造函数，无遗漏、无头像端点 |
| 种子数据 | 家庭 10、用户 1/2、宠物 101/102、照片 9001–9048（咪咪 45 + 旺财 3）、样本 501–508（5+3）、日记 7001–7006，与报告一致 |
| 200–500 ms 随机延迟 | `200 + nextInt(301)`，闭区间一致 |
| 信封无数据时省略 `data` | `_envelope` 用 `if (data != null)`，与 `include_if_null: false` 配套 |
| 分页 page/size/sort 白名单 | `_paging` 夹取 1–100；`_validateSort` 拒绝非法字段/方向 |
| 单飞刷新 | `Completer` + `_refreshing` 锁，只有一个刷新在飞；重放带 `__retried__` 防循环 |
| 令牌吊销 | 移除/退出/转让/解散都调用 `_revokeTokens`，后续请求返回 401/10003（当前行为；D2 通过后 Mock 只保留登出等账号级吊销） |
| 严格日期解析 | `DateFormat('yyyy-MM-dd HH:mm:ss')` / `('yyyy-MM-dd')`，无 `DateTime.parse` |
| 请求体不携带 familyId | 全部 Repository 均未发送 `familyId`，仅 Mock 内部使用 |
| Mock 图片 640×640 | PNG 头解析确认 3 张均为 640×640 |
| build_runner 2.17.1 已移除 `--delete-conflicting-outputs` | pub 缓存中该参数位于 “Removed options, kept to not break old command lines”，报告 §4 与 `env.md` 的说法正确 |

---

## 2. 必须处理的问题

### B-R1（P0）新增照片 ID 与种子照片冲突

**证据**

- `lib/core/mock/mock_store.dart:186`：`int _nextPhotoId = 9046;`
- 种子先给宠物 101 生成 45 张（9001–9045），再给宠物 102 生成 3 张（9046–9048），见 `mock_store.dart:1529`–`1574`。

**后果**

1. 第一次上传返回 `id = 9046`，但 `_photoById(9046)` 命中的是**旺财的种子照片**（列表里先插入的那条）。
2. `GET /photos/9046` 返回错误宠物（petId 102）的数据，客户端会出现“刚传的照片变成旺财的”。
3. `PATCH/DELETE /photos/9046` 实际改/删的是旺财的种子照片。
4. 第二、三次上传继续撞 9047、9048，直到 9049 才恢复。
5. 幂等重发返回的仍是同一个 9046，表面正常，因此很容易漏测。

**修复**

最小改动：`_nextPhotoId = 9049`。

更稳妥：在 `_seed()` 末尾按实际最大值同步，避免以后调整种子数量再次踩坑：

```dart
void _syncNextIds() {
  _nextPhotoId = _photos.fold<int>(9000, (m, p) => p.id > m ? p.id : m) + 1;
  _nextSampleId = _samples.fold<int>(500, (m, s) => s.id > m ? s.id : m) + 1;
  _nextDiaryId = _diaries.fold<int>(7000, (m, d) => d.id > m ? d.id : m) + 1;
}
```

**回归用例（必须加）**

上传（petId=101）→ 断言返回 `id ≥ 9049` → `GET /photos/{id}` 返回同一 `id` 且 `petId=101`。

---

### B-R2（P1）“Mock 登录重启保持并落 /pets”不成立

**证据**

- Mock 状态全部在内存：单例 `MockStore.instance`（`mock_store.dart:160`–`188`），令牌是随机串（`:450`–`454`）。
- 鉴权只查内存映射：`_accessTokens[token]`（`:441`–`448`）。
- 但客户端把令牌写进了 secure storage，并在启动时恢复：`secure_store.dart:14`–`45`、`main.dart:19`–`25`。

**实际链路**

冷启动/热重启后：

1. `main()` 从 secure storage 读到旧 token，路由守卫认为“已登录 + 有家庭”，落到 `/pets`；
2. 页面第一次请求 `GET /api/v1/pets`，新进程的 `_accessTokens` 里没有该 token → `401 10003`；
3. 拦截器拿旧 refresh token 去刷新，`_refreshTokens` 里同样没有 → 再次 `401 10003`；
4. `_clearAndNotify()` 清空会话 → 回到 `/login`。

所以“重启保持登录”只成立到第一帧，随后必然被踢回登录页。报告 §8.1 第 3 条按现在的实现跑会失败。

**推荐决策：采用方案 A（自描述 Mock token）**

理由：方案 B 只是把“重启后掉登录”写成预期，与 C 步验收第 3 条和产品直觉相悖；方案 A 约 20 行、只在 `USE_MOCK=true` 生效，不影响真实后端，也便于后续测试“吊销后旧 token 被拒”的场景。

方案 A（按此实现，Mock 专用）：把 userId 编进 token，未知 token 可从字符串恢复身份。

```dart
final Set<String> _revoked = <String>{};

String _newToken(String kind, int userId) =>
    '$kind.$userId.${List.generate(32, (_) => '0123456789abcdef'[_random.nextInt(16)]).join()}';

int? _userIdOf(String? token, String kind) {
  if (token == null || _revoked.contains(token)) return null;
  final parts = token.split('.');
  if (parts.length != 3 || parts[0] != kind) return null;
  final id = int.tryParse(parts[1]);
  return id == null || _userById(id) == null ? null : id;
}

// 两个发放点：_issueLogin:415-416、_refresh:392-393
final access = _newToken('mock-a', userId);
final refresh = _newToken('mock-r', userId);

// _authUser：先查内存映射，再解析字符串
final userId = _accessTokens[raw] ?? _userIdOf(raw, 'mock-a');

// _refresh：先查内存映射，再解析字符串
final userId = _refreshTokens[token] ?? _userIdOf(token, 'mock-r');
// 轮换后把用掉的旧 refresh 记入 _revoked，否则解析回退会让它继续可用
_revoked.add(token);

// _revokeTokens：先把该用户的 token 记入 _revoked，再清空映射
```

> **不要只加“解析回退”就完事**：如果 `_userIdOf` 不拦截 `_revoked`，`_revokeTokens`（登出/移除/转让）和 refresh 轮换都会失效——旧 token 删了内存映射却仍能靠字符串恢复身份，B-R4 里“旧 refresh 失效”的用例会直接失败。
>
> 进程重启后 `_revoked` 为空，secure storage 中现存的 token 可正常恢复身份，这正是 D1 想要的效果；被吊销过的旧 token 在重启后理论上会“复活”，但 Mock 是进程内单账号场景，实际不可达，报告中注明即可。

Mock 只在 `USE_MOCK=true` 时挂载，接受“自描述 token”不涉及真实安全性。

> 改完后，已安装设备 secure storage 里的旧 48 位十六进制 token 无法解析，会触发一次重新登录；这是一次性升级成本，报告里注明即可。

方案 B（**不采用**）：不改代码，把 C 步验收项改成“登录后直接进入 /pets；重启后回到登录页属预期”，并在报告中说明 Mock 不模拟令牌持久化。保留它只是备选；若你否决 D1，才需要改用此口径，且 §8.1 第 3 条同步改写。

无论选哪个，都必须让报告与实际行为一致。

---

## 3. 报告文本需要修改的地方

### B-R3（P1）账号不存在不是 10001

**原文（第 77 行）**

> 登录：正确密码 200；错误密码 401 / 10002；账号不存在 10001 语义一致

**问题**

- 契约 §9：`10001 = 账号已注册`，只在注册时出现；`10002 = 账号或密码不正确`，登录时使用。
- 实现是正确的：`_login` 对“账号不存在”和“密码错误”都返回 `10002`（`mock_store.dart:375`–`377`），避免账号枚举。
- 原句把两个码的含义写反了，会误导后续写登录页的人。

**改为**

> 登录：正确密码 200；错误密码与不存在的账号均返回 `401 / 10002`（不区分，防账号枚举）；`10001` 仅用于注册时“账号已注册”。

### B-R5（P2）接口清单口径

**原文（第 67 行）**

> 认证 4 个、家庭与成员 8 个、宠物 5 个、样本 1 个、照片 2 个、日记 2 个、配置 1 个

**问题**

- 这里的“5/1/2/2”是**路径常量**的个数，不是端点个数；`/pets/{id}/samples`、`/pets/{id}/photos`、`/pets/{id}/diaries` 被算进了“宠物”，而 `DELETE /samples/{id}` 单独算“样本 1 个”。
- 契约实际是 **30 个方法端点**：认证 4、家庭 8、宠物 4、样本 3、照片 5、日记 5、配置 1。

**改为**

> `ApiPath` 用 23 个常量/构造函数覆盖契约 §2–§8 的 30 个方法端点：认证 4、家庭与成员 8、宠物 4、样本 3（样本列表 GET/POST + 删除 1）、照片 5、日记 5、配置 1。

### B-R6（P2）模型数量

**原文（第 46–47 行）**

> 7 组 freezed + json_serializable 模型（Appendix A）

**问题**

附录 A 是 8 个实体（User / Family / Member / Pet / Photo / PetSample / Diary / LoginResult）；实际是 **7 个模型文件、18 个类**，`Member` 在 `family.dart`、`PetSample`/`SamplePage` 在 `pet.dart`。

**改为**

> 7 个 freezed 模型文件、18 个类，覆盖附录 A 的 8 个实体及 4 个分页/结果包装类。

### B-R7（P2）上传校验差距要写明

报告 §3.3 只写了“幂等 + 10% 注入 50201”，没写 Mock 不校验大小与格式。契约 §6.2 要求服务端按 10 MB、jpeg/png/heic 并真实解码校验，Mock 目前任何文件都收。

**推荐决策：按下面两项改（D7）**

- 代码（`mock_store.dart:928` 附近，取到 `file` 之后、生成 id 之前）：

```dart
const maxBytes = 10 * 1024 * 1024;
if (file.length > maxBytes) return _fail(ErrorCode.uploadRejected);
final ext = (file.filename ?? '').split('.').last.toLowerCase();
if (!const <String>{'jpg', 'jpeg', 'png', 'heic'}.contains(ext)) {
  return _fail(ErrorCode.uploadRejected);
}
```

- 同时把 10% 随机 `uploadRejected` 从参数校验**之前**移到**之后**（现在 `mock_store.dart:909` 在校验前，非法请求可能被 50201 掩盖，测试断言会不稳定）。
- 报告（原报告 §3.3）加一句：“Mock 不做真实解码，10 MB/MIME 仅按大小与扩展名模拟；真实校验由后端负责。”

### B-R2 对应的 §8.1 措辞

按 D1 采用方案 A 后，第 3 条验收保持“**Mock 登录后重启仍落 `/pets`**”不变。
仅当你否决 D1、改走方案 B 时，才改成：

> Mock 登录后直接落 `/pets`；**重启应用会回到登录页**（Mock 令牌只存在于进程内），真实后端接入后再验证“重启保持登录”。

---

## 4. 可验证性缺口

### B-R4（P1）“临时脚本验证、脚本已删除”不可接受

报告第 18 行称“上轮已用临时脚本逐项验证 §11 主要场景，全部符合预期（脚本已删除）”。问题有三：

1. **无工件**：无法复跑、无法回归，后续任何 Mock 改动都失去保护。
2. **已证明漏项**：B-R1 的 ID 冲突属于“上传 → 查看详情”主链路，说明当时至少有一条路径没覆盖。
3. **当前 Mock 不可独立测试**：
   - 构造函数私有、只有单例（`mock_store.dart:161`–`163`），测试之间无法隔离状态；
   - `Random()` 未注入种子（`:182`），上传有 10% 随机失败，契约测试会偶发红；
   - `MockControl` 是静态开关，无重置方法。

**返工**

1. **按 D5 实现**：`@visibleForTesting factory MockStore.forTest({int seed = 0})`，内部走 `MockStore._(random: Random(seed))`（把 `_random` 从 `final` 改为构造函数注入）；暴露 `resetForTest()` 清空集合并重新 `_seed()`；`MockControl.resetForTest()` 复位静态开关。
2. 提交 `test/contract/mock_contract_test.dart`，至少覆盖：
   - 登录：管理员/成员成功；错误密码与不存在账号均 10002；
   - 401：单飞刷新 + 重放成功；refresh 轮换后旧 refresh 失效；
   - 权限：成员调管理员接口 40300；唯一管理员退出 20004；名称不匹配 20005；无效邀请码 20002；
   - 隔离：无家庭 404/20008；跨家庭资源 404；
   - 上传：首次 201 → **按返回 id 再查详情**（直接防 B-R1）→ 重复 clientRequestId 同 id；
   - 样本：重复登记 50002；照片关联样本时改归属/删除 50003；
   - 时间轴/日记：分页 total/page/size、非法 sort 10005；
   - 日期：`yyyy-MM-dd` 严格解析。
3. 报告里把“临时脚本”改成“`test/contract/mock_contract_test.dart`，可复跑”。

---

## 5. 客户端缺口与 C 步验收方案

### B-R8（P2）只实现了 401，没有 20007 / 10004

契约 §2.5 要求：

| 场景 | 处理 |
|---|---|
| `403 20007` 家庭已解散 | 清家庭缓存，跳 `/family/setup` |
| `403 10004` 账号停用 | 清会话，跳登录并提示 |

实际 `TokenRefreshInterceptor` 只判断 `401 / 10003`（`api_interceptors.dart:162`），这两个分支没有任何处理。

**推荐决策：先补 `10004`；`20007` 随 D2（契约 V1.3）一起补（D8）**

1. `ApiClient` 增加 `onFamilyLost` 回调，`providers.dart:34` 里传入 `() => ref.read(sessionControllerProvider).updateFamily(null)`。`SessionController.updateFamily` 已存在（`session.dart:50`），传入 null 后路由守卫会跳到 `/family/setup`，不需要新增路由逻辑。
2. 在 `TokenRefreshInterceptor.onError` 计算 `needsRefresh` **之前**按错误码精确分支（注意：不要用“任意 403”判断，`40300` 是业务权限错误，必须原样上抛）：

```dart
if (code == ErrorCode.accountDisabled) {
  await _onAuthLost();          // 清会话 → 守卫跳登录
  handler.next(err);
  return;
}
if (code == ErrorCode.familyDissolved) {
  await _onFamilyLost();        // updateFamily(null) → 守卫跳 setup
  handler.next(err);
  return;
}
```

3. `20007` 在当前“解散即 bump tv”策略下**基本不可达**（用户先收到 401，见 B-R9）；只有 D2 通过后它才会按 §2.5 正常出现。因此先补 `10004`，`20007` 的实现代码可以先写好、由 D2 决定是否真正生效。

---

### B-R11（P1）双模拟器联调在 Mock 下无效

**证据**

- `MockStore` 是进程内单例（`mock_store.dart:160`–`163`），全部状态在内存，没有监听任何端口。
- 两台模拟器 = 两个 App 进程 = **两套互不相通的数据**。

**后果**

报告 §8.2 计划用 `emulator-5556`（`petgd_api35_b`）做双账号联调，但在 `USE_MOCK=true` 下：

- 设备 A 移除成员 2，设备 B 上的成员 2 仍能访问；
- 设备 A 上传的照片，设备 B 的相册看不到；
- 转让管理员后，两台设备的角色不会互相刷新。

也就是说，**跨设备的成员变更无法用当前 Mock 验证**，这条验收项按现在的方案跑只会得到“看起来没生效”的假象。

**推荐决策：C 步采用单机双账号（D3）**

理由：C 步要验证的是“成员状态变更后权限是否即时生效”，本质是同一份数据上的状态机；单机切换账号能在同一个 `MockStore` 内完整验证，成本最低。只有课程明确要求“两台设备实物演示”时，才需要下面第二行方案。

| 方案 | 做法 | 成本 | 结论 |
|---|---|---|---|
| **单机双账号（采用）** | 同一台设备用登录页/调试面板切换账号，验证移除、退出、转让、解散；状态在同一 MockStore 内，逻辑一致 | 低，需 B-R12 的入口 | **C 步按此执行** |
| 共享 Mock 服务 | 把 Mock 逻辑搬到本地 HTTP 服务（Mockoon 或 Dart shelf 脚本），两台设备都 `USE_MOCK=false`、`API_BASE` 指向 `10.0.2.2` | 中高 | 仅当必须双设备演示时启用，不阻塞 C 步 |
| 等后端 | AT-08 的双设备部分推迟到后端接入后 | 低 | 不采用：单机已能覆盖验收点 |

相应地，原报告 §8.2 的“双模拟器双账号联调”验收项要改为“**同一设备切换账号验证成员变更**”。

---

### B-R12（P2）AT-08 没有可操作入口

**证据**

- `debug_page.dart` 只有登录、注册、错误密码、静默刷新、登出和 32 条路由跳转。
- FIG.06–10 的成员页面目前都是 `PlaceholderPage`，没有任何按钮。
- `FamilyRepository` 已经实现了 `removeMember / transferAdmin / leave / dissolve`，只是没有调用方。

**后果**

C 步无法实际执行 AT-08（移除、退出、转让、解散），只能靠临时脚本或 curl，又回到 B-R4 的“不可复现”问题。

**推荐决策：调试面板补 4 个动作，不推迟 AT-08（D4）**

- 目标 userId 从 `GET /families/current` 的 `members` 列表里选（移除/转让时排除 `isMe` 的成员）。
- 四个动作直接调已有的 `FamilyRepository`，放在调试面板新增的“家庭”分区，仅 Mock/DEBUG 下可见，随调试页一起在上线前删除：
  - **移除成员**：`removeMember(userId)` → 成功后调 `current()` 刷新本地家庭与成员；
  - **转让管理员**：`transferAdmin(userId)` → 成功后调 `current()`；若 D2 未通过，调用者会被强制登出，动作结果直接提示“已转让，需要重新登录”；
  - **退出家庭**：`leave()` → `sessionController.updateFamily(null)`；
  - **解散家庭**：`dissolve(confirmName)`（输入当前家庭名，模拟 FIG.10 二次确认）→ `updateFamily(null)`。
- 这样 AT-08 在 C 步即可按 B-R11 的单机双账号方式实际执行，不再依赖临时脚本或 curl。

---

## 6. 契约级风险（不属 B 步返工，但会影响 C 步验收）

### B-R9（P3）转让/解散后令牌立即失效，与契约自身描述矛盾

**事实**

- 契约 §3.6：转让后“双方 `token_version + 1`”，同时要求“客户端收到后必须重新拉取 `/families/current`”。
- 契约 §3.8：解散后“全成员 `token_version + 1`”。
- 契约 §2.5：解散应通过 `403 20007` 让客户端跳 `/family/setup`。
- Mock 忠实实现了上述 tv 语义（`mock_store.dart:596`–`597`、`629`–`633`）。

**矛盾**

- 转让接口返回 200 后，调用者自己的 token 已被吊销；再请求 `/families/current` 必然 401，刷新也因 tv 不一致失败 → **调用者被强制登出**，根本走不到“重新拉取”。
- 解散后同理：所有成员先收到 401，而不是 §2.5 写的 403/20007 → 实际路径是“登出 → 重新登录 → 无家庭 → setup”。

这与 C-11 记录的“被移除成员实际走 401”是同一类问题。SRS 的 AT-08 期望“角色/成员状态即时刷新”，当前方案会表现为“双方重新登录”。

**推荐决策（契约 V1.3）：采用方案 1——令牌只随“账号级”变化失效（D2）**

规则：

1. **bump tv 仅限账号级**：修改密码、账号停用、管理员强制下线、登出。
2. **家庭级变化不再 bump tv**：转让管理员、被移除、主动退出、解散家庭、家庭信息变更。
3. 鉴权过滤器（每个受保护请求）从数据库读取当前用户的 `family_member` 与 `family.status`，授权判断以库为准，JWT 的 `role` claim 只作提示：
   - 成员关系不存在（被移除/已退出）→ `403 20008`（无家庭），客户端跳 `/family/setup`；
   - 家庭 `status = 0` → `403 20007`，客户端清家庭缓存跳 `/family/setup`；
   - 角色以 `family_member.role` 为准，转让后调用者与被转让者都**保持登录**。
4. 课程规模下直接查库即可（家庭个位数成员）；生产环境再加 60 s Caffeine，并接受最长 60 s 的权限延迟。
5. refresh 时按数据库重新计算 `fid`：无成员关系则签发不带 `fid` 的令牌，客户端随后自然进入“无家庭”流程。

**不采用方案 2**：转让响应下发调用者新令牌只修复调用者，被转让者仍需重新登录，且多一套令牌同步逻辑，客户端更容易出错。

需要同步修订契约：§2.5（增加“被移除 → 403 20008”、把“家庭级变化 bump tv”删掉）、§3.6（转让不再 bump）、§3.8（解散不再 bump）、§9 错误码说明、AT-08 验收描述，以及本报告引用的 C-11 记录。**B 步代码不要绕过这个决定。**

**D2 通过后 Mock 也要同步（否则 C 步 AT-08 仍会按旧语义跑）**：去掉转让（`mock_store.dart:596`–`597`）与解散（`:629`–`633`）里的 `_revokeTokens` 调用，移除/退出的调用同样去掉。Mock 的每个业务入口本来就会重新查 `_activeMembership` 与 `family.status`，去掉吊销后自然得到：被移除/退出 → `20008`、解散 → `20007`、转让后角色即时生效。登出仍保留 `_revokeTokens`（账号级）。

---

## 7. 其余 P3 偏差

| 编号 | 位置 | 问题 | 推荐处理 |
|---|---|---|---|
| B-R10.1 | `mock_store.dart:844` | 删除跨家庭样本返回 `50001 照片不存在`，语义错；契约也没有“样本不存在”码 | **改为幂等 204**：只在本家庭样本里查找，找不到（含跨家庭）返回 `204` 且不删除；不新增错误码（D6） |
| B-R10.2 | `mock_store.dart:777`、`872`、`1043` | `sort` 只校验不应用，三个列表永远按 desc 排 | **实现 `字段,asc\|desc`**：解析方向，`asc` 时反转比较器；三个列表统一处理（D10） |
| B-R10.3 | `family_repository.dart:51`–`60`、`family.dart:8`–`21` | 契约 §3.2 的创建家庭响应含 `myRole`，但 `Family` 模型没有该字段，Repository 解析时丢弃 | **`Family` 增加可空 `String? myRole`** 并解析；`FamilyBrief` 保持不动（D11） |
| B-R10.4 | `pubspec.yaml:9`–`27` | 未引入 `tflite_flutter`，与《技术选型说明》§3 不同；`ml/README.md` 说明 V1 不实现，但报告 §7 偏差表没登记 | **不改依赖**；在原报告 §7 偏差表补“识别支线 V1 延期，不引入 `tflite_flutter`”（D9） |
| B-R10.5 | `photo_repository.dart:57` | 原判断“Dio 默认 `application/octet-stream`”不准确：Dio 5.11.1 的 `MultipartFile.fromFile` 会用 `lookupMediaType(filename)` 按扩展名推断，只有扩展名缺失/未知才回退 `octet-stream` | **不改代码**，只修正两份报告的口径；上传页对无扩展名文件可选显式传 `contentType`（D12） |
| B-R10.6 | `mock_store.dart:384`–`402` | `_refresh` 不校验 `user.status`，停用账号仍能刷新 | **`_refresh` 增加 `status == 0 → 吊销该 refresh 并返回 10004`**，与登录一致 |

---

## 8. 返工顺序

1. **B-R1**：按最大值同步 `_nextPhotoId`，加“上传 → 按返回 id 查详情”回归用例。
2. **B-R2**：按 D1 实现自描述 Mock token（`_newToken(kind, userId)` + `_userIdOf` + `_revoked` 拦截集合）。
3. **B-R4**：加 `forTest(seed)` / `resetForTest()` / `MockControl.resetForTest()`，提交 `test/contract/mock_contract_test.dart`。
4. **B-R7**：`_uploadPhoto` 增加 10 MB 与扩展名白名单，随机失败注入点移到校验之后。
5. **B-R3 / B-R5 / B-R6**：修订原报告文本；B-R7、B-R10.5 的口径也一并改，保证两份报告不冲突。
6. **B-R8**：按 D8 补 `10004` 拦截；`20007` 代码可先写好，是否生效由 D2 决定。
7. **B-R9**：按 D2 定稿契约 V1.3，同步 §2.5 / §3.6 / §3.8 / §9 / AT-08 与 C-11 记录；Mock 去掉转让/解散/移除/退出的 `_revokeTokens` 调用。
8. **B-R10**：按 D6/D9/D10/D11/D12 逐项处理。
9. **B-R11 / B-R12**：原报告 §8.2 改为“单机双账号验证成员变更”；调试面板补移除/转让/退出/解散 4 个动作。
10. 每步完成后重跑 `flutter analyze` 与 `flutter test`，结果记入 C 步开工前的基线。

---

## 9. 复核命令与实测结果

```bash
export PATH="/d/flutter/bin:$PATH"
cd /d/dev/pet_growth_app

flutter analyze
# 13 issues found. (0 error / 0 warning)

flutter test
# All tests passed!

unzip -l build/app/outputs/flutter-apk/app-debug.apk | grep "lib/"
# lib/arm64-v8a/  lib/armeabi-v7a/  lib/x86_64/
# APK 大小 154 MB

diff docs/api-contract.md /c/Users/Administrator/Documents/Qoder/2026-12-01/4a012eeb/api-contract-v1.0.md
# 无差异（848 行）
```

---

## 10. 结论

B 步（骨架 + 契约层）可以进入 C 步，骨架本身不需要推翻。**硬前提只有两个：B-R1（照片 ID 冲突）必须先修，B-R2 必须按 D1 定案**；否则 C 步验收第 3 条会得到必然失败的“假阴性”，上传链路也会在真机演示时暴露“照片变成旺财”的问题。其余工作按 §8 的顺序推进，其中 D2（契约 V1.3）必须在 AT-08 验收前定稿，D3/D4 决定 C 步的验收方式与入口。
