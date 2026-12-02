# F 步批次一报告：登录 / 注册 / 创建加入家庭（FIG.01–03）

日期：2026-12-02
范围：FIG.01 登录、FIG.02 注册、FIG.03 创建/加入家庭。复审报告 `frontend-gap-review.md` 中的 G1–G4（P1）闭环；F-2 上传/缓存生命周期、F-3 分页/样例分段、F-4 会话提示/错误码口径/调试入口门控与构建变量均未开工，待单独确认。
约束：仅 Android / debug；全部接口走 Mock（`USE_MOCK` 默认 true）；不改 `docs/api-contract.md`（V1.3 冻结）；不改路由表（32 条固定）；不加依赖；业务代码无 URL 字面量、错误提示统一 `ApiException.userMessage`；契约优先于设计稿，契约没有的能力不伪造。

## 1. 完成内容

| 设计 | 实现 | 说明 |
| --- | --- | --- |
| FIG.01 登录 | `lib/features/auth/login_page.dart` 重写 | 品牌点 + 「仅家庭可见」、手写体标题「把两只猫的日子，攒成册。」+ 副标题；白卡内「账号」「密码」（`login-account`/`login-password`，密码可见性切换 `login-toggle-password`）；空值校验「请输入账号」「请输入密码」；失败内联 `login-error`（文本取 `ApiException.userMessage`，不展示错误码）；`login-submit` 提交中禁用并显示 loading；底部「忘记密码？暂不支持找回」「密码不明文保存 · 传输加密」；「还没有账号？」`login-to-register` → `/register`；`kDebugMode` 下保留「调试面板」`login-debug`。成功 `applyLogin` 后 toast「登录成功」。 |
| FIG.02 注册 | `lib/features/auth/register_page.dart` 重写 | AppBar「创建账号 · 第 1 / 2 步」+ 返回登录；引导文案「一个账号只归属一个家庭…」；字段 `register-account`（4–64 位且必须手机号/邮箱）、`register-nickname`（选填，≤32）、`register-password`（8–32 且字母+数字）、`register-confirm`（两次一致）；客户端校验文案：「账号需 4–64 位」「请输入手机号或邮箱」「密码需 8–32 位」「密码需同时包含字母和数字」「昵称最多 32 个字」「两次输入的密码不一致」；失败内联 `register-error`（`userMessage`）；`register-submit` 提交 loading；说明卡与「注册之后」两步说明（创建家庭 / 用邀请码加入，非可点）；「已有账号？」`register-to-login` → `/login`。成功走 `applyLogin` 自动登录、toast「注册成功」，由守卫落到 `/family/setup`。 |
| FIG.03 创建 / 加入家庭 | `lib/features/family/family_pages.dart` 内 `FamilySetupPage` 重写 | 替换原占位页。标题「家庭 · 尚未归属」+ 规则说明卡；分段 `setup-tab-create` / `setup-tab-join`。创建：`setup-family-name`（1–64，超长「家庭名称最多 64 个字」）、`setup-create-submit`「创建并进入」；加入：`setup-invite-code`（不做长度校验，交服务端）、`setup-join-submit`「加入家庭」。错误内联 `setup-error`。成功统一 `_enter`：`ref.invalidate(familyOverviewProvider)` → `sessionController.updateFamily(familyId)` → 守卫跳 `/pets`，toast「家庭已创建」/「已加入家庭」。已属家庭（20001）时 `_recoverExisting` 调 `GET /families/current` 回填并直接进入，toast「已进入家庭」；回填失败退回 `ErrorCode.familyExists` 文案。 |
| 数据 / 会话 | 复用既有 `authRepository`、`familyRepository`、`SessionController` | 无新增数据层；登录/注册返回 `LoginResult`（含可选 `family`），注册自动登录；`updateFamily` 通知 go_router 重定向。 |
| Mock | `mock_store.dart`（未改） | 既有注册/登录/创建/加入分支已满足契约：注册 201 自动签发 tokens、账号 4–64 手机/邮箱、密码 8–32 字母+数字、10001/10005、创建 20001/10005、加入 20001/20002、种子家庭 10 `K3M9QX`。本批零新增 Mock 分支、未改契约。 |
| 共享复用 | `AppColors`/`AppSpacing`/`AppRadius` + 既有表单视觉 | 无新依赖、无 URL 字面量；错误统一走 `ApiException.userMessage`。 |

## 2. 关键决策

1. **D2 注册即登录**：契约 register 201 返回 tokens 与 `family:null`，前端不额外造「注册后去登录」一步，直接 `applyLogin`，由守卫进 `/family/setup` 完成「第 2 / 2 步」。
2. **D3 账号同时接受手机号与邮箱**：校验正则 `^1\d{10}$` 或邮箱形态，文案「请输入手机号或邮箱」；不按设计稿只收手机号。
3. **D4 错误提示只取 `userMessage`**：登录/注册/家庭三页的失败均为内联文案（`login-error`/`register-error`/`setup-error`），不出现 10001/10002/20002 等码；码到文案的映射沿用 `ApiException.userMessage`。
4. **D5 忘记密码不做入口**：契约无找回能力，按设计稿保留「忘记密码？暂不支持找回」静态文案，不放置可点击链接、不伪造流程。
5. **D6 邀请码不做前端长度校验**：契约只定义 20001/20002，具体码格式属服务端；前端仅做非空校验，错误回显「邀请码无效或已过期」由 `userMessage` 决定。
6. **D7 20001 自适应回填**：创建/加入命中「已在家庭」时，调 `/families/current` 拿现状并 `updateFamily`，避免把用户卡在 setup；该接口也已存在于既有仓库。
7. **D8 同页双 Tab 而非两条路由**：创建与加入合并在 `/family/setup`，不改 32 条路由表；Tab 只切换卡片内容，提交按钮各自独立。
8. **D9 调试入口保留在登录页且仅 debug 可见**：维持既有验收/联调习惯，`kDebugMode` 门控；F-4 若统一门控另行处理，本批不动。

## 3. 验证证据

- `flutter analyze`：0 error / 0 warning / 35 info（全部为既有 `package:flutter/material.dart` 弃用提示，无新增类型问题）。
- `flutter test`：104 项全部通过（E-2 的 93 项 + 本批新增 11 项）。
  - 新增 `test/widgets/auth_pages_test.dart`（11 项）：空账号密码阻断；错误账号只显示 `userMessage`（不出现 10002）；登录成功写 familyId 10 并见「小院一家」；注册入口跳到 `/register`；密码规则/两次不一致客户端拦截（register 调用 0 次）；重复账号「该账号已被注册」（不出现 10001）；注册成功自动登录落到 `/family/setup`（昵称回填、secure store 已写、location 断言）；创建家庭写 familyId 88、名称 trim、「梧桐里 3 号」；创建命中 20001 回填 familyId 77「旧家」；邀请码加入写 familyId 66、trim `K3M9QX`、「朋友家」；无效邀请码「邀请码无效或已过期」（不出现 20002）。
- 模拟器 emulator-5554 实机验收（截图 `.acceptance/f/01–07`）：
  - `01-fig01-login.png` 登录页：品牌点/标题/副标题、白卡账号密码、登录按钮、忘记密码静态文案、「注册新账号」「调试面板」。
  - `02-fig01-validate.png` 空表单点登录：客户端校验「请输入账号」「请输入密码」。
  - `03-fig01-error.png` 输入错误密码：内联「账号或密码不正确」（`userMessage`，无错误码）。
  - `04-fig02-register.png` 注册页：第 1/2 步、四字段、注册之后说明卡、创建账号。
  - `05-fig03-setup.png` 注册成功（toast「注册成功」）自动登录 → `/family/setup`「尚未归属」，创建/邀请码两 Tab。
  - `06-fig03-created-pets.png` 填写「Test Home」创建 → `POST /families 201` → `/pets`：0 只宠物 · 1 位成员、QA-May 管理员。
  - `07-fig03-joined-pets.png` 退出登录另注册 QA-Join（13700006789）→ 邀请码 `K3M9QX` 加入 → 小院一家 3 位成员（QA-Join 成员）、toast「已加入家庭」。
  - 说明：验收窗口内 App 进程被系统重启过一次，Mock 为进程内存储，旧 token 在重启后失效返回 401/10003，客户端按既有语义清会话回 `/login`（符合守卫预期，非本批回归）；随后在同一进程内重做注册→创建/加入均通过。

## 4. 遗留 / 下一步

- **F-2 上传/缓存生命周期、F-3 分页/样例分段、F-4 会话提示/错误码口径/调试入口门控与构建变量**：按复审报告分批，本批未动，停机等确认。
- 登录页「调试面板」目前仅 `kDebugMode` 门控；若 F-4 要求更强的构建期开关，届时统一。
- 创建/加入家庭成功后的缓存失效目前只 `invalidate(familyOverviewProvider)`；如 F-4 引入更多跨页缓存，再统一失效清单。
- 按步骤闸门：F-1（FIG.01–03）完成，停机等确认；不以本报告自动开工 F-2 及后续批次。
