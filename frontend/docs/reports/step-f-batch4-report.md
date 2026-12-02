# F 步批次四报告：一致性与释放前清理（G8 / G9 / G10 / G11 / G12 + 刷新失败）

日期：2026-12-02
范围：复审报告 `frontend-gap-review.md` 中的 G8（10004/20007/20008 无用户提示）、G9（错误码展示口径不一）、G10（FIG.27 缺少重试引导）、G11（/debug 未门控）、G12（构建参数默认值隐患）与 F-3 尾项「刷新失败不加提示」。按用户决策执行：刷新失败不加提示；`USE_MOCK` 默认值改为 `kDebugMode`。
约束：仅 Android / debug；全部接口走 Mock；不改 `docs/api-contract.md`（V1.3 冻结）；路由表 32 条不变；不加依赖；业务代码无 URL 字面量；错误提示统一 `ApiException.userMessage`；契约优先于设计稿。

## 1. 完成内容

| 项 | 实现 | 说明 |
| --- | --- | --- |
| 一次性会话提示通道 | `lib/app/providers.dart:35-56` | 新增 `sessionNoticeProvider`（`StateProvider<String?>`，进程内、展示即清空）。`onAuthLost` 在 10004 时写入「账号已停用，已退出登录」再 `expire()`；`onFamilyLost` 按 20007/20008 分别写入「家庭已解散，已退出家庭」/「你已被移出或已退出家庭」，仅 `updateFamily(null)`，保留令牌。 |
| 登录页提示 | `lib/features/auth/login_page.dart:39-42,109-113` | 首帧读取并清空 `sessionNoticeProvider`，以 `SessionNoticeBanner`（key `login-session-notice`）展示；重新进入登录页不会重复出现。 |
| 家庭 setup 页提示 | `lib/features/family/family_pages.dart:40-43,184-188` | 同构消费，key `setup-session-notice`；被移出/家庭解散后落到 `/family/setup` 顶部即见原因。 |
| 通用横幅组件 | `lib/core/widgets/session_notice_banner.dart` | 两页共用的浅底 + 感叹号横幅，沿用既有色板与圆角。 |
| 错误码展示统一 | `lib/features/**` 各页面 | 所有面向用户的错误文案（SnackBar / 空态 / 表单错误 / 待重试条目原因）一律取 `ApiException.userMessage`，不再拼接 `code`/`message`；页面只保留兜底文案（如「加载相册失败，请稍后重试」）。 |
| FIG.27 重试引导 | `lib/features/album/album_pages.dart:1951` | 上传失败弹层改为「可重试；若持续失败，请更换照片。」，与「再次保存 / 放弃这次上传」按钮并列。 |
| /debug 门控 | `lib/app/router.dart:44,187` | 仅 `kDebugMode` 注册 debug 路由；redirect 对 debug location 直接放行（会话失效后仍停在面板便于连续验收），其余正式路由照常被登录/家庭守卫带走。release 构建不存在该路由。 |
| 构建参数 | `lib/app/env.dart:6-18` | `USE_MOCK` 默认值由 `true` 改为 `kDebugMode`：debug 直接跑 Mock，release 不再默认落 Mock（`--dart-define` 仍可显式覆盖）。 |
| 验收触发器 | `lib/core/mock/mock_store.dart` `removeMembershipForTest`；`lib/features/debug/debug_page.dart` | 新增测试专用「把用户移出当前家庭」；调试面板新增「会话失效（F-4 验收）」段：`debug-disable-self`（停用当前账号 10004）、`debug-remove-self`（模拟被移出家庭 20008），点击后发一次受保护请求并回显 code 与 userMessage。 |

## 2. 关键决策

1. **提示放 `StateProvider` 而非 `SecureStore`**：这是跨一次跳转的一次性 UI 提示，进程内即可；不落盘避免重启后旧提示重现，也不引入持久化口径。
2. **10004 清令牌、20007/20008 只清家庭**：与契约语义一致——停用不可恢复需重新登录；家庭失效后令牌依然有效，用户可直接建/加入新家庭，重新登录不会跳过提示，所以两条路径都必须展示。
3. **刷新失败不加提示（用户决策）**：静默刷新失败属于可自愈路径（下一次请求会再刷新），加提示会干扰正常浏览；仅当刷新返回业务码时才进入 10004/20007/20008 提示分支。
4. **/debug 对 redirect 放行**：10004/20008 触发后 App 会停在调试面板（便于单机反复验收），需再点一条正式路由才会被守卫带到 /login 或 /family/setup 看到横幅；这只在 debug 构建存在，不影响正式路由行为。
5. **`USE_MOCK` 默认跟随 `kDebugMode`（用户决策）**：消除「release 漏改开关连 Mock」的隐患；debug 验收无需额外 dart-define。
6. **验收触发器走调试面板而非改产品流**：20008 单机无法同时维持成员会话与管理端移除，故用 MockStore 测试钩子 + 面板动作确定性触发；该段仅在 debug 面板，随面板整体上线前删除。

## 3. 验证证据

- `flutter analyze`：0 error / 0 warning / 36 info（全部为既有 `package:flutter/material.dart` 弃用 info；较 F-3 的 35 条 +1，来自新增 `session_notice_banner.dart`）。
- `flutter test`：126 项全部通过（F-3 的 120 项 + 本批新增 6 项）。
  - `test/session_notice_test.dart`（新文件）+3：
    - 「F-4 10004 写入停用提示并清空会话」：管理员登录后 Mock 停用，GET /pets 抛 10004；提示为「账号已停用，已退出登录」，令牌清空、`hasToken=false`。
    - 「F-4 20008 写入被移出提示、清家庭但保留令牌」：成员登录后被移除，GET /pets 抛 20008；提示为「你已被移出或已退出家庭」，令牌保留、家庭上下文清空。
    - 「F-4 20007 写入解散提示、清家庭但保留令牌」：管理端解散家庭后成员请求抛 20007；提示为「家庭已解散，已退出家庭」，令牌保留。
  - `test/widgets/auth_pages_test.dart` +2：
    - 「F-4 登录页展示会话失效提示且只消费一次」：横幅出现并清空 provider；离开再回登录页不再出现。
    - 「F-4 家庭 setup 页展示家庭失效提示且只消费一次」：setup 页展示「家庭已解散，已退出家庭」且 provider 被清空。
  - `test/widgets/album_pages_test.dart` +1：「F-4 相册分页可加载超过服务端单页上限的 111 张」（4 页拉满 111 张、`hasMore=false`、无 `loadMoreError`，验证分页不会被 100 条上限截断）。
- 模拟器 emulator-5554 实机验收（debug 构建，截图 `.acceptance/f4/01–04`）：
  - `01_debug_data_source.png` 调试面板环境区：`数据源：Mock（USE_MOCK=true）`、`API_BASE=http://10.0.2.2:8080`，证明 debug 默认走 Mock 的新默认值生效。
  - `02_fig27_retry_hint.png` FIG.27 上传失败弹层：「可重试；若持续失败，请更换照片。」+「再次保存 / 放弃这次上传」。
  - `03_login_10004_notice.png` 调试面板「停用当前账号（10004）」→ 请求返回 10004 → 跳 `/login`，登录页顶部横幅「账号已停用，已退出登录」。
  - `04_setup_20008_notice.png` Mock 登录阿May →「模拟被移出家庭（20008）」→ 请求返回 20008 → 跳 `/family/setup`，顶部横幅「你已被移出或已退出家庭」，令牌保留（登录态仍在）。
  - 说明：20007 单机无端上触发器（无法在成员会话存续时由同一设备完成解散），由 `session_notice_test` 覆盖，UI 路径与 20008 相同（同为 setup 横幅，仅文案由拦截器按 code 区分），报告内注明。

## 4. 遗留 / 下一步

- **20007 端上触发缺失**：单设备无法构造「成员在线 + 管理端解散」，本批以测试覆盖 + 与 20008 共用 UI 路径说明；如需端上验证可后续增加调试面板动作（如「解散当前家庭并刷新」）。
- **调试面板整体为临时物**：`/debug` 路由、F-4 触发器与 MockStore 测试钩子均随面板在上线前删除，属既定清理项。
- F 步四批全部完成（F-1 认证/建家、F-2 上传缓存、F-3 分页分段、F-4 一致性清理）；后续 FIG.19–22 端侧识别与后端联调仍不在本期范围。
- 按步骤闸门：F-4 完成，停机等确认；不以本报告自动开工下一步。
