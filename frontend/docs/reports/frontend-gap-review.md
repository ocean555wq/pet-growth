# 前端缺口复审报告（E 步完成后）

日期：2026-12-02
复审对象：`lib/` 当前前端实现、`docs/reports/step-e-batch1-report.md` / `step-e-batch2-report.md` 声称范围
方式：只读代码 + 重跑 `flutter analyze` / `flutter test` + 对照 `designs/FIG-01–32.png` 与 `docs/api-contract.md`（V1.3）
约束：本报告只做复审与决策建议，不改代码、不改测试、不改契约、不改路由表；未开始识别、未开始后端联调。

## 0. 结论摘要

- 业务主链路页（FIG.04–18、FIG.23–32）已实现，E-1/E-2 报告声称的 93 项测试与 34 条 info 已复现通过。
- **唯一整组未实现的正式设计页是 FIG.01–03**：登录仍是“骨架期临时 Mock 按钮页”，注册与创建/加入家庭仍是 `PlaceholderPage`。这不是样式差异，而是**新用户无法注册、任何“无家庭”账号（新注册 / 退出 / 被移出 / 家庭解散）都进入死路**——列为 P1。
- 另有五类需要补齐的工程项：待上传队列生命周期（P2）、本机缓存语义不真实（P2）、单页 100 条上限与分段计数失真（P2）、账号停用/家庭失效无提示（P3）、上传失败文案与错误码展示一致性（P3）。
- FIG.19–22 按 D9（V1 暂缓端侧识别）保持占位，属已登记延期，不计入本次缺口。

## 1. 复验基线

| 项 | 复验结果 |
| --- | --- |
| `flutter analyze` | 0 error / 0 warning / 34 info；34 条全部为 `package:flutter/material.dart` 弃用提示（与 E-2 报告一致） |
| `flutter test` | 93 项全部通过（与 E-2 报告一致） |
| 路由 | 33 条 `GoRoute` = 32 个 FIG 路由 + `/debug`；`/register`、`/family/setup`、`/upload/failed` 均存在 |
| E 证据 | `.acceptance/e/00–20` 截图存在，覆盖 FIG.23–32 与关键流程 |
| 历史证据 | `.acceptance/c/06-fig01-loggedout.png`、`09-fig02-register.png`、`34-restart-family-setup.png` 仍能证明 FIG.01–03 是占位态（登录页此后未改动） |

> 环境说明：本机 `flutter` 不在 PATH，复验使用 `/d/flutter/bin/flutter.bat`。

## 2. 缺口清单

| 编号 | 优先级 | 缺口 | 证据 | 影响 |
| --- | --- | --- | --- | --- |
| G1 | **P1** | FIG.01 登录页仍是临时占位：无账号/密码输入、无注册入口、无表单校验与 loading 态 | `lib/features/auth/login_page.dart:8`、`:59`、`:61`；`.acceptance/c/06-fig01-loggedout.png` | 真实用户无法登录（只能点硬编码 Mock 账号）；`/register` 在 UI 中不可达 |
| G2 | **P1** | FIG.02 注册页仍是 `PlaceholderPage`，注册流程未接 | `lib/features/auth/register_page.dart:10`；`.acceptance/c/09-fig02-register.png` | 新用户无法创建账号；注册接口与 Mock 实际已就绪（见 3.1） |
| G3 | **P1** | FIG.03 创建/加入家庭仍是 `PlaceholderPage`；无家庭状态成为死路 | `lib/features/family/family_pages.dart:23`；`lib/app/router.dart:192-195`；`.acceptance/c/34-restart-family-setup.png` | 新注册、退出家庭、被移出、家庭解散后都无法创建/加入家庭，只能靠调试页或重装 |
| G4 | **P2** | 待上传队列仅内存、无全局入口、可被覆盖；登出/重启不清理暂存文件；同设备换号可看到上一账号的暂存照片 | `lib/features/album/album_data.dart:81`、`:156-160`；`lib/features/album/album_pages.dart:303-307`；`lib/features/me/me_pages.dart:86-93` | 失败后返回相册即无法再进入 FIG.27；再次上传会覆盖旧 pending 并泄漏旧暂存文件；换号存在隐私暴露 |
| G5 | **P2** | “清除本机缓存”不真实：`cached_file` 无任何写入方，暂存上传目录不计入/不清理，但页面文案声称退出登录会清除本机缓存 | `lib/data/local/app_database.dart:31-36`、`:42-54`；`lib/features/me/me_pages.dart:62`、`:230`、`:324` | 缓存永远 0 B，清除是空操作；暂存文件长期堆积；文案与事实不符 |
| G6 | **P2** | 相册/日记/样本均单页 `size=100`；相册“参考样本/我上传”分段基于时间轴首页过滤，未用样本接口 | `lib/features/album/album_data.dart:16`；`lib/features/album/album_pages.dart:121-127`、`:181-189`、`:227-234`；`lib/features/diary/diary_data.dart:10`；`lib/features/recognize/sample_data.dart:12`、`:32` | 超过 100 条后，列表被截断、分段计数与日期范围失真、样本可能完全不出现在“参考样本”页 |
| G7 | **P3** | 10004 账号停用仅静默踢回登录，无提示（契约 §2.5 要求“清会话，跳登录并提示”）；20007/20008 亦无原因说明 | `lib/app/providers.dart:39-45`；`lib/core/api_interceptors.dart:166-173`；契约 §2.5 | 用户被登出/被移出/家庭解散时不知道发生了什么 |
| G8 | **P3** | 上传失败原因文案：Mock 随机 50201 对合法文件显示“文件过大或格式不支持” | `lib/core/error_code.dart:33`、`:62`；`lib/features/album/album_pages.dart:1527` | 验收/调试时误判为文件问题；真实后端下文案本身符合契约 |
| G9 | **P3** | 登录页与家庭动作 toast 显示“错误码 + 文案”，与 E 步页面“统一 `userMessage`”的约定不一致 | `lib/features/auth/login_page.dart:36`；`lib/features/family/family_actions.dart:14`；`lib/features/family/family_pages.dart:272` | 用户侧出现内部错误码；重写 FIG.01–03 后应统一 |
| G10 | **P3** | `/debug` 在非 debug 构建也可达，且可无鉴权切换账号、注册、执行家庭动作 | `lib/app/router.dart:185`；`lib/features/debug/debug_page.dart:10` | 若携带真实后端发版，存在越权操作与测试入口泄漏风险 |
| G11 | **P3** | 构建默认 `USE_MOCK=true`、`API_BASE=10.0.2.2:8080`；漏传 `--dart-define` 会静默使用 Mock | `lib/app/env.dart:8-16` | 联调/发版构建容易误连 Mock，表现为“接口全部成功但数据是假的” |
| G12 | **P3** | 测试缺口：FIG.01–03、待上传/缓存生命周期、>100 分页均无用例 | `test/` 目录现状 | 补齐上述功能时没有回归网 |

## 3. 重点项说明

### 3.1 G1–G3（P1）FIG.01–03 认证与建家尚未实现

**现状**

- `LoginPage` 只有“临时 Mock 登录（管理员）”“错误密码登录”“进入调试面板”三个按钮，没有输入框，也没有“注册新账号”入口（`login_page.dart:61-87`）。
- `RegisterPage` 与 `FamilySetupPage` 直接返回 `PlaceholderPage`（`register_page.dart:10`、`family_pages.dart:23`）。
- 路由守卫是“无家庭 → `/family/setup`”（`router.dart:192-195`），而 setup 是占位页，所以**所有无家庭状态都停在死路**：新注册账号、退出家庭、被管理员移出、家庭解散后均无法继续使用。

**好消息：数据层已就绪，缺的只是页面**

- `AuthRepository.register({account, password, nickname})` 已实现（`lib/data/repositories/auth_repository.dart:13-56`）。
- `FamilyRepository.create(name)` / `join(inviteCode)` 已实现（`lib/data/repositories/family_repository.dart:12-15`、`:44-61`）。
- Mock 已按契约支持：注册 201 自动登录、10001 账号已注册、10005 参数不合法；创建家庭 201、20001 已有家庭；加入家庭 200、20002 邀请码无效（`lib/core/mock/mock_store.dart:564-620`）。
- 调试页的“注册无家庭用户”已验证注册后落 `/family/setup`（`debug_page.dart:55-66`）。

**按设计图与契约应实现的内容**

1. FIG.01 登录
   - 账号/密码输入、密码可见性切换、登录按钮 loading/禁用、键盘避让。
   - 登录成功 `sessionController.applyLogin`；错误统一 `error.userMessage`（10002 账号或密码不正确、10004 账号已停用）。
   - 底部“还没有账号？注册新账号”跳 `/register`；不再默认展示临时 Mock 按钮。
   - 设计图有“忘记密码？”，但**契约 V1.3 没有找回密码接口**，本期不实现（见 D3）。
2. FIG.02 注册
   - 字段：账号、昵称（可选）、密码、确认密码；客户端校验契约规则（账号 4–64 手机号或邮箱；密码 8–32 且同时含字母与数字；昵称 1–32）。
   - 错误：10001 → “账号已注册”；10005 → 参数不合法文案；提交防重复。
   - 成功直接使用返回令牌自动登录（契约 §2.1），因 `family=null`，守卫自然落 `/family/setup`。
3. FIG.03 创建/加入家庭
   - 同一页两个入口：创建（家庭名称，1–64）与邀请码加入。
   - 创建成功 / 加入成功后必须调用 `sessionController.updateFamily(family.id)`（当前守卫只看 `SessionState.familyId`），并 `invalidate(familyOverviewProvider)`；否则页面停在 setup。
   - 错误：20001 已有家庭（应改调 `/families/current` 回填家庭后离开 setup）、10005 名称不合法、20002 邀请码无效/过期/次数用尽。
   - 成功后由守卫自动落 `/pets`。

**两处设计稿与契约冲突，按契约执行**

- 设计 FIG.02 注“第一版只支持邮箱注册” vs 契约 `account` 允许手机号或邮箱 → **按契约，两种都接受**（D2）。
- 设计 FIG.03 提示“8 位字母数字” vs 契约示例与 Mock 生成均为 **6 位**（`mock_store.dart:1562-1566`）→ **不要硬编码 8 位**，只做非空/trim，格式交给 20002（D3）。

### 3.2 G4（P2）待上传队列与暂存文件生命周期

现状与风险：

- `PendingUploadController` 只存在内存（`album_data.dart:142-160`），App 重启即丢；暂存副本落在 `Documents/uploads/`（`album_data.dart:81-91`），重启后无人引用、无人清理。
- `/upload/failed` 只在失败瞬间 `push`（`album_pages.dart:303-307`）；用户返回相册后**没有 banner/入口再次进入**，pending 仍在内存里但不可见。
- 再次发起上传会直接覆盖 pending（`pendingUploadProvider.notifier.set`），上一份暂存文件成为孤儿。
- 登出只清 `cached_file` 与内存 provider（登录码、当前宠物），**不清 pending、不删 uploads**（`me_pages.dart:86-93`）。同设备换号后，若进入 `/upload/failed` 会看到上一账号暂存的照片与描述，属于隐私问题。

推荐处理（D6）：

1. 相册页在有 pending 时显示顶部 banner：“上次上传没有完成 · 去重试”，点击 `push('/upload/failed')`。
2. 新上传前若已有 pending：提示“尚有未完成的上传”，让用户先处理或明确放弃；不要静默覆盖。
3. 登出时清空 pending 并删除 `uploads/`；App 启动时清理 `uploads/` 孤儿（pending 不跨进程，保留文件无意义）。
4. 不引入跨重启上传队列（V1 规模不需要）；如后续需要，再上本地持久化。

### 3.3 G5（P2）本机缓存语义

现状：

- `cached_file` 表没有任何写入方（全仓仅 `app_database.dart` 读写），`getCacheSize()` 恒为 0。
- 真正占空间的是上传暂存目录，但它既不计数也不清理。
- “我的”页却显示“清除本机缓存 0 B”，并在退出登录弹窗与页脚写“本机缓存会一并清除”（`me_pages.dart:62`、`:324`）。

推荐处理（D7）：把 `uploads/` 目录纳入“本机缓存”的大小统计与清理范围，退出登录一并删除；`cached_file` 表保留给后续识别特征缓存。这样“清除本机缓存”立即变成真实动作，也顺带修复 G4 的孤儿文件。

### 3.4 G6（P2）100 条上限与分段计数

现状：

- 时间轴、日记、样本、样本候选全部固定 `page=1,size=100`。
- 相册三个分段直接对首页 `page.list` 过滤（`album_pages.dart:121-127`），分段计数也来自首页（`:181-189`）；“参考样本”分段没有使用已有的 `/pets/:id/samples` 接口。
- 超过 100 条后：列表只显示首页 + 一行“仅展示最近 100 张/篇”，但“参考样本/我上传”可能漏项、计数偏小、日期范围偏窄。

推荐处理（D8）：

1. 相册“参考样本”分段改用 `sampleListProvider`（已有，`sample_data.dart`），计数取样本接口 `total`。
2. 时间轴与日记改为分批加载（建议 `size=30`，滚动到底加载下一页），总计用 `page.total`。
3. “我上传”没有服务端筛选接口，计数在未全部加载时标注“基于已加载”，不做假总数。
4. 样本登记候选 `availablePhotosProvider` 同样改为分页，避免“相册里有照片但候选为空”。

### 3.5 G7（P3）会话/家庭失效无提示

- 10004：拦截器清会话后只 `expire()`，用户直接回到登录页，没有“账号已停用”的提示；契约 §2.5 明确要求“跳登录并提示”。
- 20007/20008：`onFamilyLost` 只把 `familyId` 置空，守卫送到 `/family/setup`；用户看到的是“创建/加入家庭”占位页，不知道是被移出还是家庭已解散。

推荐处理（D9）：增加一个内存态 `lastSessionNoticeProvider`（或等价机制），在拦截器写入 10004/20007/20008 对应文案，登录页/家庭页顶部展示一次；不伪造服务端信息。

### 3.6 G8–G12（P3）一致性与释放前清理

- G8：`50201` 的契约文案就是“文件过大或格式不支持”，真实后端语义正确；Mock 的 10% 随机失败会让合法文件也显示该文案。建议在 FIG.27 增加一句“可重试；若持续失败请更换照片”，验收时使用调试开关，不改契约文案。
- G9：登录页、`leaveFamily`、移除成员等少数位置仍显示“错误码 + 文案”，与 E 步页面统一 `userMessage` 不一致；重写 FIG.01–03 时一并改为只显示 `userMessage`（调试页保留错误码）。
- G10：把 `/debug` 路由注册包在 `kDebugMode` 内；验收包保留，release 不注册。
- G11：在构建脚本/文档中固化 `--dart-define=USE_MOCK=false --dart-define=API_BASE=...`；Mock 模式下建议在调试页或启动 banner 明示“Mock 数据”。
- G12：补 FIG.01–03 widget 测试、待上传/缓存生命周期测试、>100 分页测试。

## 4. 建议的下一步批次

按步骤闸门，以下只是建议，不在本报告后自动开工；需确认后逐批执行。

### F-1（P1）认证与建家：FIG.01–03

- 只改 UI 与少量会话衔接，不改契约、不改路由表、不改 Mock。
- 验收：注册 → 创建家庭 → `/pets`；注册 → 邀请码加入 → `/pets`；退出/被移出/解散 → setup 可重新创建或加入；10001/10002/10004/20001/20002/10005 文案正确。
- 测试：登录校验与错误、注册校验/重复账号/自动登录、创建家庭 20001/10005、加入家庭 20002、成功后 `updateFamily` 落 `/pets`。

### F-2（P2）上传与缓存生命周期

- pending banner、覆盖保护、登出清理、启动清孤儿、`uploads/` 计入缓存大小与清除。
- 测试：失败→返回相册可见 banner；再次上传不静默覆盖；登出后 pending/暂存清空；缓存大小随暂存文件变化。

### F-3（P2）分页与相册分段

- 样本分段改用样本接口；时间轴/日记/候选分页加载；计数用真实 `total`。
- 测试：>100 条时列表可继续加载、样本分段计数与样本页一致。

### F-4（P3）一致性与释放前清理

- 10004/20007/20008 提示、错误码展示统一、`/debug` 门控、构建参数固化。

## 5. 关键决策（集中）

| 编号 | 决策 | 理由 |
| --- | --- | --- |
| D1 | **FIG.01–03 作为下一批 P1 先做，先于后端联调** | 认证与建家是进入其他所有页面的前提；当前无家庭状态是死路 |
| D2 | 注册账号按契约同时接受**手机号或邮箱**，不采纳设计稿“只支持邮箱”的限制 | 契约 V1.3 优先；服务端规则已定 |
| D3 | 邀请码**不硬编码 8 位**，只做 trim/非空，格式错误交给 20002 | 契约示例与 Mock 均为 6 位，设计稿“8 位”与实现冲突 |
| D4 | 找回密码本期不实现，登录页不放置可点击入口 | 契约 V1.3 无接口；需 V1.4 才能做 |
| D5 | 注册成功直接 `applyLogin`（自动登录），不额外调登录接口 | 契约 §2.1 明确返回令牌 |
| D6 | 创建/加入家庭成功后必须 `updateFamily(family.id)` 并刷新家庭概览；20001 时改拉 `/families/current` 回填 | 守卫只认 `SessionState.familyId`，否则停在 setup |
| D7 | 待上传：会话内 banner + 覆盖保护 + 登出清理 + 启动清孤儿；不做跨重启队列 | 以最小改动修掉“看不见、覆盖、泄漏”三个问题 |
| D8 | `uploads/` 纳入本机缓存统计与清理；`cached_file` 保留给后续识别缓存 | 让“清除缓存/退出登录清理”变成真实行为 |
| D9 | 相册“参考样本”改用样本接口；时间轴/日记/候选分页；未全量加载的“我上传”标注“基于已加载” | 不在客户端伪造总数；服务端无“我上传”筛选接口 |
| D10 | 10004 增加“账号已停用”提示；20007/20008 在 setup 页展示原因 | 契约 §2.5 要求 10004 提示；20007/20008 提升可解释性 |
| D11 | 用户侧 toast 只显示 `userMessage`；错误码只保留在调试页 | 与 E 步页面约定一致，避免暴露内部码 |
| D12 | `/debug` 仅在 `kDebugMode` 注册；release 构建固化 `USE_MOCK=false` 与 `API_BASE` | 防止测试入口与 Mock 数据进入发布包 |
| D13 | FIG.19–22 维持占位，不引 `tflite_flutter`，不伪造识别状态 | 沿用 D9 决策，等待识别支线 |
| D14 | 本报告只登记缺口，不改代码/测试/契约/路由 | 按常设复审规则 |

## 6. 不在本次范围

- FIG.19–22 端侧识别（D9 延期）。
- 真实后端联调、`USE_MOCK=false` 的接口差异验证。
- 契约变更（找回密码、邀请码长度、上传失败文案等）。
- 任何页面视觉重做；本报告只列功能缺口。

## 7. 验收建议

- F-1 完成后新增 `.acceptance/f/` 截图：FIG.01 输入态、FIG.02 校验/成功、FIG.03 创建成功、邀请码加入成功、退出/被移出后回到 setup 可恢复。
- 每批完成复跑 `flutter analyze` 与 `flutter test`，并在批次报告中写明新增用例数与截图编号。
- 测试至少覆盖：10001/10002/10004/20001/20002/10005 的页面文案与路由结果；创建/加入后的 `familyId` 写入；pending 覆盖保护与登出清理；`>100` 条列表的继续加载与计数一致性。
