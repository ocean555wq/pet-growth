# 宠物成长记录系统 · 前后端接口契约

| 项 | 内容 |
|---|---|
| 文档编号 | PET-API-001 |
| 版本 | V1.3.1 |
| 日期 | 2026-12-02 |
| 依据 | 需求规格说明书 V1.3（PET-SRS-001）、技术选型说明 V1.0（PET-TSD-001）、系统设计说明书 V1.4（PET-SDD-001） |
| 适用 | Flutter 客户端 / Spring Boot 服务端 / Mock 服务 |
| 状态 | 字段与接口已定稿；附录 C 的待确认项需评审后生效 |

**本文档是三份上游文档未覆盖部分的有效补充。冲突时权威顺序：本文档附录 C 裁定 > 技术选型说明 > 系统设计说明书 > 需求规格说明书。** 上游文档若与本文档不一致，以上游文档的 §"错误码""权限矩阵""家庭生命周期"为准，字段与响应结构以本文档为准。

---

## 0. 使用说明

- 客户端开发：`Prompt 1` 生成 `docs/api-contract.md` 时直接使用本文档；Mock 服务的响应必须与本文档逐字段一致。
- 服务端开发：Controller / DTO / Flyway 建表均以本文档为准；附录 C 裁定过的部分不要再按旧文档实现。
- 任何一方改动本契约，必须同时更新版本号与变更记录（§12），否则视为 bug。

---

## 1. 通用约定

### 1.1 基地址

| 环境 | Base URL | 说明 |
|---|---|---|
| 本地 / Mock | `http://10.0.2.2:8080` | Android 模拟器访问宿主机 |
| 测试 | `https://api-test.example.com` | 待定 |
| 生产 | `https://api.example.com` | TLS 终止于 Nginx |

接口前缀统一 `/api/v1`（媒体资源除外）。客户端通过 `--dart-define=API_BASE=...` 注入，代码中禁止硬编码。

### 1.2 请求头

| Header | 值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | 上传接口为 `multipart/form-data` |
| `Authorization` | `Bearer <accessToken>` | 除公开接口外必填 |
| `X-Trace-Id` | 客户端生成 UUID | 可选，服务端未收到则自行生成 |

### 1.3 统一响应壳

所有接口（含错误）均返回 HTTP 200 以外的**语义状态码**，响应体固定为：

```json
{
  "code": 0,
  "message": "ok",
  "data": {},
  "traceId": "a1b2c3d4e5f6"
}
```

| 字段 | 类型 | 说明 |
|---|---|---|
| code | int | 0 表示成功；其他见 §9 |
| message | string | 服务端可直接展示的提示文案，客户端**优先使用本地文案**，仅在未知 code 时兜底展示 |
| data | object \| null | 业务数据；失败时为 null |
| traceId | string | 32 位以内十六进制；日志排查用 |

**空值约定**：服务端 Jackson 配置 `default-property-inclusion: non_null`，**可选字段为空时不会出现在 JSON 中**。客户端所有可空字段必须按缺失处理，禁止使用 `!` 强解。

### 1.4 分页

请求：

```
GET /api/v1/pets/{petId}/photos?page=1&size=20&sort=shotDate,desc
```

| 参数 | 类型 | 默认 | 约束 |
|---|---|---|---|
| page | int | 1 | ≥1，从 1 开始 |
| size | int | 20 | 1–100，超过 100 按 100 处理 |
| sort | string | 见 §1.5 | `字段,asc\|desc`，只接受白名单字段 |

响应：

```json
{ "code": 0, "message": "ok",
  "data": { "list": [], "total": 0, "page": 1, "size": 20 },
  "traceId": "..." }
```

服务端必须在排序末尾追加 `id` 作为稳定排序键，并保证翻页无重复、无遗漏。

### 1.5 排序白名单

| 资源 | 允许字段 | 默认 |
|---|---|---|
| photo | `shotDate`、`createdAt`、`id` | `shotDate,desc` |
| diary | `createdAt`、`updatedAt`、`id` | `createdAt,desc` |
| petSample | `createdAt`、`id` | `createdAt,desc` |
| pet | `createdAt`、`id` | `id,asc` |

白名单外的字段一律返回 `422 {code:10005}`，禁止拼接原始字符串进 SQL。

### 1.6 时间、日期与数值

| 类型 | 格式 | 示例 |
|---|---|---|
| 时间（DATETIME(3)） | `yyyy-MM-dd HH:mm:ss`，东八区 | `2026-12-01 15:08:30` |
| 日期（DATE） | `yyyy-MM-dd` | `2025-03-14` |
| ID | JSON number（int64） | `1024` |
| 布尔 | `true` / `false` | — |

- 毫秒被丢弃，前端展示与比较**不得依赖毫秒**。
- ID 固定为 number，服务端不得序列化为字符串（Dart 的 int 是 64 位，无精度问题）。
- 客户端解析统一用 `intl` 的 `DateFormat('yyyy-MM-dd HH:mm:ss')`，禁止用 `DateTime.parse`（它按 ISO8601 解析，会失败）。

### 1.7 字段命名

- JSON 字段全部**驼峰**（`shotDate`、`createdByName`）。
- 数据库列全部**下划线**（`shot_date`、`created_by`），由 MyBatis-Plus 的 `map-underscore-to-camel-case` 自动映射，**不需要手写 `@TableField`**。
- 枚举一律**大写字符串**：角色 `ADMIN` / `MEMBER`；用户状态 `status` 用 0/1 数字。

### 1.8 幂等

| 场景 | 机制 |
|---|---|
| 照片上传 | 请求体必带 `clientRequestId`（客户端首次进入上传页时生成 UUID，重试时复用）。`(familyId, clientRequestId)` 唯一。重复提交返回**原记录 + HTTP 200**，不返回 409。 |
| 删除类操作 | 天然幂等：目标已删除仍返回 204 |

### 1.9 媒体资源地址

- 服务端**直接返回完整 URL**：`url`（原图）与 `thumbUrl`（缩略图），客户端**不得自行拼接路径**。
- 开发期 `/media/**` 静态映射且 permitAll；生产期改为鉴权下载或短期签名 URL，**只影响 URL 的值，不影响接口结构**。
- 客户端展示统一走 `cached_network_image`，缓存键使用 `url`。

---

## 2. 认证

### 2.1 注册

`POST /api/v1/auth/register` · 公开

```json
{ "account": "13800001111", "password": "abc12345", "nickname": "小林" }
```

| 字段 | 必填 | 规则 |
|---|---|---|
| account | 是 | 4–64 位，手机号或邮箱格式，全局唯一 |
| password | 是 | 8–32 位，必须同时包含字母与数字 |
| nickname | 否 | 1–32 字；省略时服务端存 NULL，展示名回退为 account 脱敏 |

响应 `201`：

```json
{ "code": 0, "message": "ok", "data": {
    "accessToken": "eyJ...", "refreshToken": "eyJ...",
    "tokenType": "Bearer", "expiresIn": 1800,
    "user": { "id": 1, "account": "13800001111", "nickname": null, "status": 1, "createdAt": "2026-12-01 15:08:30" },
    "family": null
  }, "traceId": "..." }
```

失败：`409 {code:10001}` 账号已注册；`400 {code:10005}` 参数不合法。

> **契约决定**：注册成功直接返回令牌（自动登录），省掉一次登录请求。客户端拿到后无需再调 `/auth/login`。

### 2.2 登录

`POST /api/v1/auth/login` · 公开

```json
{ "account": "13800001111", "password": "abc12345" }
```

响应 `200`：与 2.1 完全相同的结构；`family` 为 `null` 表示无家庭（客户端据此跳创建/加入页）。

失败：`401 {code:10002}` 账号或密码不正确；`403 {code:10004}` 账号已停用。

### 2.3 刷新令牌

`POST /api/v1/auth/refresh` · 携带 refreshToken（放在 body，不放 Header）

```json
{ "refreshToken": "eyJ..." }
```

响应 `200`：

```json
{ "code": 0, "message": "ok", "data": {
    "accessToken": "eyJ...", "refreshToken": "eyJ...",
    "tokenType": "Bearer", "expiresIn": 1800 }, "traceId": "..." }
```

服务端必须校验 refreshToken 中的 `tv` 与数据库 `token_version` 一致，否则 `401 {code:10003}`。

> **契约决定**：refresh **不返回** user / family，避免客户端在刷新时意外改写登录态。刷新后客户端另调 `/families/current` 获取家庭状态（或沿用本地缓存）。

### 2.4 登出

`POST /api/v1/auth/logout` · 需登录

```json
{ "refreshToken": "eyJ..." }
```

响应 `204`。服务端执行 `token_version + 1` 并清缓存，**所有已签发令牌立即失效**。

### 2.5 令牌与 401 处理

| 项 | 值 |
|---|---|
| 算法 | HS256 |
| claims | `sub`=userId、`fid`=familyId（无家庭时缺省）、`role`=ADMIN/MEMBER、`tv`=tokenVersion、`iss`=pet-growth、`iat`、`exp` |
| access TTL | 30 分钟 |
| refresh TTL | 7 天 |

客户端拦截器行为（必须实现，Mock 期也要生效）：

| 场景 | 处理 |
|---|---|
| 无 token 访问受保护接口 | 跳登录 |
| 收到 `401 {code:10003}` | **静默刷新一次**并重放原请求；刷新请求本身返回 401 则清空本地会话并跳登录 |
| 并发多个 401 | 只允许一个刷新在飞，其余请求挂起等待同一个 Completer 结果 |
| 收到 `403 {code:20007}`（家庭已解散） | 清家庭缓存，跳 `/family/setup` |
| 收到 `{code:20008}`（已被移出/已退出家庭） | 清家庭缓存，跳 `/family/setup` |
| 收到 `403 {code:10004}`（账号停用） | 清会话，跳登录并提示 |

**令牌失效范围（V1.3 裁定）**：`token_version` 只随**账号级**变化递增——修改密码、账号停用、管理员强制下线、登出。家庭级变化（转让管理员、移除成员、主动退出、解散家庭、家庭信息变更）**不再递增** `token_version`；鉴权过滤器在每个受保护请求上以数据库中的 `family_member` 与 `family.status` 为准：

- 成员关系不存在（已被移除/已退出）→ `{code:20008}`，客户端清家庭缓存并跳 `/family/setup`；
- 家庭 `status = 0` → `403 {code:20007}`，客户端同上；
- 角色（ADMIN/MEMBER）以 `family_member.role` 为准，JWT 的 `role` claim 仅作提示，转让后双方**保持登录**。

> 20008 的 HTTP 状态：`/families/current` 与其余受保护接口均可返回 `404` 或 `403`（Mock 统一返回 `404`）；客户端**必须按 `code` 判断**，不得依赖状态码。

> **勘误**：技术选型说明 §11 末句"刷新返回 20001（已有家庭）以外的「无家庭」状态即跳转"，其中 20001 系笔误——refresh 不会返回 20001。正确逻辑：刷新成功后调 `/families/current`，返回 404/无家庭即跳创建页。

---

## 3. 家庭与成员

### 3.1 查询当前家庭

`GET /api/v1/families/current` · 需登录 · 任意角色

无家庭时返回 `404 {code:20008}`（**新增**，见 §9）。

响应 `200`：

```json
{ "code": 0, "message": "ok", "data": {
    "family": { "id": 10, "name": "小院一家", "status": 1,
                "inviteExpiresAt": "2026-12-08 00:00:00", "inviteRemainingUses": 5,
                "createdAt": "2026-11-01 09:00:00" },
    "myRole": "ADMIN",
    "myUserId": 1,
    "members": [
      { "userId": 1, "account": "13800001111", "displayName": "小林", "role": "ADMIN", "joinedAt": "2026-11-01 09:00:00", "isMe": true },
      { "userId": 2, "account": "13900002222", "displayName": "阿May", "role": "MEMBER", "joinedAt": "2026-11-03 20:11:00", "isMe": false }
    ]
  }, "traceId": "..." }
```

> **契约决定（填补接口缺口）**：三份文档都没有"成员列表"接口，而 FIG.04/06 必须有。这里把成员列表并入 `/families/current` 的一次返回——家庭规模小（个位数），不必单独分页。**不新增 `GET /families/members`。**
>
> `displayName` 由服务端计算：优先 `user.nickname`，为空则 `account` 脱敏（`138****1111`）。**客户端不要自己拼**。
>
> `inviteCode` 明文**不在本接口返回**（数据库只存 hash），仅 3.4 生成时返回一次。

### 3.2 创建家庭

`POST /api/v1/families` · 需登录 · 当前无家庭

```json
{ "name": "小院一家" }
```

响应 `201`：`data` 为 Family 对象（结构同 3.1 的 `family`，且额外含 `myRole: "ADMIN"`）。

失败：`409 {code:20001}` 已有家庭；`400 {code:10005}` 名称不合法（1–64 字）。

### 3.3 加入家庭

`POST /api/v1/families/join` · 需登录 · 当前无家庭

```json
{ "inviteCode": "K3M9QX" }
```

响应 `200`：`{ "family": {...}, "myRole": "MEMBER", "myUserId": 2 }`

失败：`409 {code:20001}` 已有家庭；`422 {code:20002}` 邀请码无效/过期/次数用尽。

### 3.4 生成或刷新邀请码

`POST /api/v1/families/invite-code` · `ADMIN`

无请求体。

响应 `200`：

```json
{ "code": 0, "message": "ok", "data": {
    "inviteCode": "K3M9QX", "expiresAt": "2026-12-08 00:00:00", "remainingUses": 5 },
  "traceId": "..." }
```

> **契约决定**：每次调用**作废旧码并生成新码**（旧码立即失效）。明文仅此一次返回，服务端只存 hash。默认有效期 7 天、可用 5 次——与设计说明书 `invite_expires_at` / `invite_remaining_uses` 一致；技术选型说明 V2 SQL 里的 `invite_used_count` **作废**，见附录 C-2。

### 3.5 移除成员

`DELETE /api/v1/families/members/{userId}` · `ADMIN` · 无请求体 · 响应 `204`

| 断言 | 失败 |
|---|---|
| 目标成员在当前家庭且有效 | `404 {code:20003}` |
| 目标 ≠ 本人 | `409 {code:20004}` |
| 目标为 MEMBER，或为 ADMIN 且家庭有效管理员数 ≥2 | `409 {code:20004}` |
| 家庭状态正常 | `403 {code:20007}` |

副作用：成员关系软删、清目标缓存。**家庭级变化不递增 `token_version`（V1.3）**：目标已签发的令牌保持有效，但后续受保护请求因成员关系不存在返回 `20008`，客户端清家庭缓存跳 `/family/setup`。幂等：目标已软删仍返回 204。

### 3.6 转让管理员

`POST /api/v1/families/members/{userId}/transfer` · `ADMIN` · 无请求体

响应 `200`：`{ "oldRole": "MEMBER", "newRole": "ADMIN" }`（视角为被转让的目标成员）

失败：目标不存在 `404 20003`；目标已是 ADMIN `409 20006`。

副作用：角色互换。**家庭级变化不递增 `token_version`（V1.3）**：双方令牌保持有效、保持登录，角色以数据库 `family_member.role` 为准；客户端收到 200 后必须重新拉取 `/families/current` 以刷新本地角色。

### 3.7 退出家庭

`POST /api/v1/families/leave` · 本人 · 无请求体 · 响应 `204`

本人为唯一管理员时返回 `409 {code:20004}`（需先转让或解散）。

副作用：成员关系软删。**家庭级变化不递增 `token_version`（V1.3）**：令牌保持有效，后续受保护请求返回 `20008`，客户端清家庭缓存跳 `/family/setup`。

### 3.8 解散家庭

`POST /api/v1/families/dissolve` · `ADMIN`

```json
{ "confirmName": "小院一家" }
```

服务端 `trim()` 后与 `family.name` 全等才通过，否则 `422 {code:20005}`。响应 `204`。

副作用：`family.status = 0`、`dissolved_at` 写入、成员关系失效。**家庭级变化不递增 `token_version`（V1.3）**：成员令牌保持有效，后续受保护请求返回 `403 {code:20007}`，客户端清家庭缓存跳 `/family/setup`。照片与日记**不立即删除**（保留期见附录 C-9）。

---

## 4. 宠物档案

### 4.1 宠物列表

`GET /api/v1/pets` · 需登录 · 任意角色

无分页，按 `id,asc` 返回当前家庭全部宠物。

```json
{ "code": 0, "message": "ok", "data": [
  { "id": 101, "name": "咪咪", "type": "猫", "avatarUrl": "https://.../101.jpg",
    "breed": "英短", "birthDate": "2023-05-01", "note": null,
    "sampleCount": 7, "recognizable": true,
    "createdAt": "2026-11-02 10:00:00", "createdBy": 1, "createdByName": "小林" }
], "traceId": "..." }
```

| 字段 | 说明 |
|---|---|
| `sampleCount` | 该宠物已登记参考样本数（服务端聚合） |
| `recognizable` | 是否达到识别门槛（`sampleCount ≥ app.recognize.sample-min-count`），客户端据此渲染 FIG.18 提示，**不要自己用数字比较** |

### 4.2 新增宠物

`POST /api/v1/pets` · 需登录 · 任意角色（含 MEMBER）

```json
{ "name": "咪咪", "type": "猫", "breed": "英短", "birthDate": "2023-05-01", "note": null }
```

| 字段 | 必填 | 规则 |
|---|---|---|
| name | 是 | 1–32 字，同家庭允许重名 |
| type | 是 | 1–32 字（第一版不做枚举限制，前端给常用选项 + 自定义） |
| breed | 否 | ≤64 字 |
| birthDate | 否 | `yyyy-MM-dd`，可为未知 |
| note | 否 | ≤500 字 |

响应 `201`：返回完整 Pet 对象。`familyId` 由服务端注入，**请求体不允许携带**。

### 4.3 宠物详情

`GET /api/v1/pets/{petId}` · 需登录 · 任意角色 · 跨家庭 `404 {code:30001}`

### 4.4 编辑宠物

`PATCH /api/v1/pets/{petId}` · `ADMIN` · 普通成员 `403 {code:40300}`

```json
{ "name": "咪咪", "breed": "英短蓝白", "note": "怕打雷" }
```

只传需要修改的字段（部分更新）。**禁止修改**：`id`、`familyId`、`petType` 之外的身份字段、`avatarUrl`（走 4.5）。

> **契约决定**：不设 `petCode` 独立字段。宠物对外标识就是 `id`（BIGINT）。技术选型说明 §7 "DTO 无 petCode" 的规则保留为"编辑接口不得修改标识"，语义不变。见附录 C-3。

### 4.5 宠物头像（**V1 不实现**）

> **已裁定（2026-12-01，项目方确认）**：第一版不做头像上传。`pet.avatar_path` 建表时保留但恒为 `NULL`，接口不开放，`Pet.avatarUrl` 恒为 `null`；客户端隐藏头像选择入口（FIG.13 / FIG.14 的头像区域显示默认占位图）。后续若要启用，再开 `POST /api/v1/pets/{petId}/avatar`（`multipart/form-data`，`ADMIN`，jpeg/png ≤2 MB，返回 `{ avatarUrl }`），不影响现有契约。

---

## 5. 参考样本

### 5.1 样本列表

`GET /api/v1/pets/{petId}/samples` · 需登录 · 任意角色

```json
{ "code": 0, "message": "ok", "data": {
    "list": [
      { "id": 501, "petId": 101, "photoId": 9001,
        "url": "https://.../9001.jpg", "thumbUrl": "https://.../9001_thumb.jpg",
        "createdAt": "2026-11-05 10:00:00", "createdBy": 1, "createdByName": "小林" }
    ],
    "total": 7, "page": 1, "size": 20,
    "sampleMinCount": 5, "modelVersion": "pet-emb-v1-int8" }, "traceId": "..." }
```

> `sampleMinCount` 与 `modelVersion` 随列表下发，客户端据此判断门槛与判断本地特征是否过期（FIG.18 用）。

### 5.2 新增样本

`POST /api/v1/pets/{petId}/samples` · 需登录 · 任意角色

```json
{ "photoId": 9001 }
```

校验：照片必须属于同家庭、同宠物；`UNIQUE(pet_id, photo_id)` 重复登记返回 `409 {code:50002}`（**新增**）。

> **契约决定**：样本来源必须是**已存在的成长照片**（`photoId` 外键），不接受直接上传——与设计说明书 §6.2(7) 一致。

### 5.3 删除样本

`DELETE /api/v1/samples/{id}` · `ADMIN` 或 `created_by == 当前用户` · 响应 `204`

> 权限与设计说明书 T-03"建议管理员及创建者"一致，按技术选型说明的已定规则执行。
>
> **幂等（V1.3）**：目标样本不存在、不可见或属于其他家庭时，一律返回 `204` 且不删除，不新增"样本不存在"错误码。

---

> **资源不存在与权限的返回口径（V1.3，C-11 裁定）**：跨家庭访问媒体资源统一按"资源不存在"处理（照片/日记/宠物 404），不暴露其存在性；成员关系缺失返回 `20008`，家庭解散返回 `20007`。

## 6. 成长照片

### 6.1 照片时间轴

`GET /api/v1/pets/{petId}/photos?page=1&size=20&sort=shotDate,desc` · 需登录

```json
{ "code": 0, "message": "ok", "data": {
    "list": [
      { "id": 9001, "petId": 101, "petName": "咪咪",
        "url": "https://.../9001.jpg", "thumbUrl": "https://.../9001_thumb.jpg",
        "shotDate": "2026-11-20", "description": "第一次晒太阳",
        "mimeType": "image/jpeg", "sizeBytes": 1834022, "width": 2048, "height": 1536,
        "isSample": true,
        "createdBy": 1, "createdByName": "小林", "createdByActive": true,
        "createdAt": "2026-11-20 18:22:10" }
    ],
    "total": 1, "page": 1, "size": 20 }, "traceId": "..." }
```

| 字段 | 说明 |
|---|---|
| `isSample` | 是否已登记为参考样本；FIG.25 改归属/FIG.26 删除前用它给提示 |
| `createdByActive` | 创建者成员关系是否仍有效；`false` 时配合 `createdByName` 显示"已移出成员" |

### 6.2 上传照片

`POST /api/v1/photos` · 需登录 · 任意角色 · `multipart/form-data`

| 表单字段 | 类型 | 必填 | 规则 |
|---|---|---|---|
| file | binary | 是 | jpeg/png/heic，≤10 MB，长边建议 ≤2048 |
| petId | string(int64) | 是 | 必须属于当前家庭 |
| shotDate | string | 是 | `yyyy-MM-dd`，缺省取当天 |
| description | string | 否 | ≤300 字 |
| clientRequestId | string | 是 | UUID ≤64 位，重试必须复用 |

响应 `201`：返回完整 Photo 对象（此时 `isSample=false`）。

校验失败：`413/415` → `422 {code:50201}` 文件超限或格式不支持（服务端必须真实解码校验，不能只看 Content-Type 和后缀）。

### 6.3 照片详情

`GET /api/v1/photos/{id}` · 需登录 · 跨家庭 `404 {code:50001}`

### 6.4 编辑照片

`PATCH /api/v1/photos/{id}` · 创建者本人 或 `ADMIN` · 部分更新

```json
{ "petId": 102, "shotDate": "2026-11-21", "description": "改成旺财" }
```

| 规则 | 失败 |
|---|---|
| 目标宠物必须在同家庭 | `404 30001` |
| 修改 `petId` 且该照片已登记为样本 | `409 {code:50003}` 请先解除样本关联 |
| 非创建者且非 ADMIN | `403 40300` |

> **契约决定**：改归属时**服务端拒绝**（不自动解绑），由客户端引导用户去 5.3 解除后再改。这比"自动解绑"更符合需求 §5"先移除其原样本关联"的措辞。

### 6.5 删除照片

`DELETE /api/v1/photos/{id}` · 创建者本人 或 `ADMIN` · 响应 `204`

已登记为样本时返回 `409 {code:50003}`（同上）。

---

## 7. 成长日记

### 7.1 日记列表

`GET /api/v1/pets/{petId}/diaries?page=1&size=20&sort=createdAt,desc`

```json
{ "code": 0, "message": "ok", "data": {
    "list": [
      { "id": 7001, "petId": 101, "content": "今天打了第一针疫苗……",
        "createdBy": 1, "createdByName": "小林", "createdByActive": true,
        "createdAt": "2026-11-20 18:22:10", "updatedAt": "2026-11-20 18:22:10" }
    ],
    "total": 1, "page": 1, "size": 20 }, "traceId": "..." }
```

列表接口可以只返回 `content` 前 100 字 + `truncated: true`，详情接口返回全文（性能考虑，**可选**；若实现则必须加 `truncated` 字段，客户端据此决定是否请求详情）。

### 7.2 新增日记

`POST /api/v1/diaries` · 需登录 · 任意角色

```json
{ "petId": 101, "content": "今天打了第一针疫苗，很乖。" }
```

| 字段 | 规则 |
|---|---|
| petId | 必填，同家庭 |
| content | 1–2000 字，必填，`trim()` 后非空 |

响应 `201`：返回完整 Diary 对象。

### 7.3 日记详情

`GET /api/v1/diaries/{id}` · 需登录 · 跨家庭 `404 {code:50004}`（**新增**）

### 7.4 编辑日记

`PATCH /api/v1/diaries/{id}` · 创建者本人 或 `ADMIN`

```json
{ "content": "今天打了第二针疫苗。" }
```

### 7.5 删除日记

`DELETE /api/v1/diaries/{id}` · 创建者本人 或 `ADMIN` · 响应 `204`

---

## 8. 客户端配置下发（**新增接口**）

`GET /api/v1/config/recognize` · 需登录

```json
{ "code": 0, "message": "ok", "data": {
    "modelVersion": "pet-emb-v1-int8",
    "sampleMinCount": 5,
    "threshold": 0.78,
    "diffThreshold": 0.05,
    "candidateLimit": 2 },
  "traceId": "..." }
```

> **缺口说明**：技术选型说明 §13 写明"阈值服务端下发，可覆盖"，设计说明书 10.3 也列了 `app.recognize.*`，但**接口清单里没有下发通道**。这里补一个只读配置接口；客户端首次启动与每次登录后各拉一次，本地缓存。模型文件本身随 App 打包，不走本接口。

---

## 9. 错误码

沿用技术选型说明 §9 的编号区段（按模块分段）。**加粗为本次新增**。

| 码 | HTTP | 含义 | 触发场景 |
|---|---|---|---|
| 0 | 200/201/204 | 成功 | — |
| **10005** | 400 | 参数校验失败 | 字段格式/长度/排序白名单不合法 |
| 10001 | 409 | 账号已注册 | 注册 |
| 10002 | 401 | 账号或密码不正确 | 登录 |
| 10003 | 401 | 登录状态失效 | 令牌过期/验签失败/版本不符 |
| 10004 | 403 | 账号已停用 | 任意接口 |
| 20001 | 409 | 已有家庭 | 创建/加入家庭 |
| 20002 | 422 | 邀请码无效或过期 | 加入家庭 |
| 20003 | 404 | 成员不存在或不属于本家庭 | 成员操作 |
| 20004 | 409 | 唯一管理员不可移除或退出 | 成员操作 |
| 20005 | 422 | 家庭名称不匹配 | 解散家庭 |
| 20006 | 409 | 目标成员已是管理员 | 转让 |
| 20007 | 403 | 家庭已解散 | 家庭内任意接口 |
| **20008** | 404/403 | 当前用户无家庭（含已被移出/已退出） | `/families/current` 与其余受保护接口均可返回 404 或 403，客户端按 `code` 判断 |
| 30001 | 404 | 宠物不存在 | 宠物相关 |
| 40001 | 422 | 样本不足 | 识别前置校验（客户端为主） |
| 40300 | 403 | 无操作权限 | 角色/归属校验失败 |
| 50001 | 404 | 照片不存在 | 照片相关 |
| **50002** | 409 | 该照片已登记为参考样本 | 重复登记样本 |
| **50003** | 409 | 照片已关联参考样本，请先解除 | 改归属/删除照片 |
| **50004** | 404 | 日记不存在 | 日记相关 |
| 50201 | 422 | 文件超限或格式不支持 | 上传 |
| 90000 | 500 | 服务异常 | 兜底 |

> 客户端必须为每个码准备本地中文文案（`error_code.dart`），不得直接展示服务端 `message` 之外的技术信息。

---

## 10. 权限矩阵（汇总）

| 接口 | 方法 | 认证 | 角色 | 数据层断言 |
|---|---|---|---|---|
| `/auth/register` | POST | 否 | — | account 唯一 |
| `/auth/login` | POST | 否 | — | status=1 |
| `/auth/refresh` | POST | refresh | — | tv 一致 |
| `/auth/logout` | POST | 是 | 任意 | — |
| `/config/recognize` | GET | 是 | 任意 | — |
| `/families/current` | GET | 是 | 任意 | 租户 |
| `/families` | POST | 是 | 任意 | 当前无家庭 |
| `/families/join` | POST | 是 | 任意 | 当前无家庭 + 邀请码有效 |
| `/families/invite-code` | POST | 是 | ADMIN | family.status=1 |
| `/families/members/{userId}` | DELETE | 是 | ADMIN | 目标≠本人；非唯一管理员 |
| `/families/members/{userId}/transfer` | POST | 是 | ADMIN | 目标为 MEMBER |
| `/families/leave` | POST | 是 | 本人 | 本人非唯一管理员 |
| `/families/dissolve` | POST | 是 | ADMIN | confirmName 全等 |
| `/pets` | GET | 是 | 任意 | 租户 |
| `/pets` | POST | 是 | 任意 | 租户 |
| `/pets/{id}` | GET | 是 | 任意 | 租户 |
| `/pets/{id}` | PATCH | 是 | ADMIN | 不可改标识 |
| `/pets/{id}/samples` | GET/POST | 是 | 任意 | 照片属本家庭同宠物 |
| `/samples/{id}` | DELETE | 是 | ADMIN 或创建者 | created_by |
| `/pets/{id}/photos` | GET | 是 | 任意 | 租户 + 分页 |
| `/photos` | POST | 是 | 任意 | clientRequestId 幂等 |
| `/photos/{id}` | GET | 是 | 任意 | 租户 |
| `/photos/{id}` | PATCH/DELETE | 是 | 创建者或 ADMIN | 样本关联校验 |
| `/pets/{id}/diaries` | GET | 是 | 任意 | 租户 + 分页 |
| `/diaries` | POST | 是 | 任意 | 租户 |
| `/diaries/{id}` | GET | 是 | 任意 | 租户 |
| `/diaries/{id}` | PATCH/DELETE | 是 | 创建者或 ADMIN | created_by |

**不变式**：`familyId` 只来自 JWT 的 `fid`，任何请求体/查询参数中出现 `familyId` 一律忽略（不报错，但也不采信）。

---

## 11. 客户端 Mock 数据要求

为了让前端在无后端时能验证全部 32 屏，Mock 必须能构造出以下状态：

| 场景 | Mock 行为 |
|---|---|
| 正常登录 | 返回 A 用户 + 家庭 + 2 成员 + 2 宠物 |
| 无家庭用户 | `family: null`，可走创建/加入 |
| 错误密码 | `401 10002` |
| 无效邀请码 | `422 20002` |
| 唯一管理员退出 | `409 20004` |
| 普通成员调管理员接口 | `403 40300` |
| 家庭已解散 | `403 20007` |
| 照片分页 | 至少 45 张，跨 3 个月，`shotDate` 分布不均 |
| 上传失败 | 10% 概率返回 `422 50201`（用于验证 FIG.27） |
| 样本不足 | 宠物 B 只有 3 张样本，`recognizable: false`（用于验证 FIG.18） |
| 识别阈值 | `/config/recognize` 返回 0.78 / 0.05 / 5 / 2 |

---

## 附录 A：实体字段字典

### User

| JSON | 类型 | 可空 | 说明 |
|---|---|---|---|
| id | int64 | 否 | |
| account | string | 否 | 手机号或邮箱 |
| nickname | string | 是 | 注册时可选填；V1 不提供修改接口 |
| status | int | 否 | 1 启用 / 0 停用 |
| createdAt | string | 否 | |

### Family

| JSON | 类型 | 可空 | 说明 |
|---|---|---|---|
| id | int64 | 否 | |
| name | string | 否 | 1–64 字 |
| status | int | 否 | 1 正常 / 0 已解散 |
| inviteExpiresAt | string | 是 | 当前邀请码过期时间 |
| inviteRemainingUses | int | 是 | 剩余次数；null 表示不限次数（当前设计为固定 5） |
| dissolvedAt | string | 是 | 解散时间 |
| createdAt | string | 否 | |

### Member

| JSON | 类型 | 可空 | 说明 |
|---|---|---|---|
| userId | int64 | 否 | |
| account | string | 否 | |
| displayName | string | 否 | 服务端计算，优先 nickname |
| role | string | 否 | ADMIN / MEMBER |
| joinedAt | string | 否 | |
| isMe | bool | 否 | 是否当前登录用户 |

### Pet

| JSON | 类型 | 可空 | 说明 |
|---|---|---|---|
| id | int64 | 否 | 对外唯一标识 |
| name | string | 否 | 1–32 字 |
| type | string | 否 | 猫/狗/… |
| avatarUrl | string | 是 | V1 恒为 null，字段保留 |
| breed | string | 是 | ≤64 |
| birthDate | string | 是 | `yyyy-MM-dd` |
| note | string | 是 | ≤500 |
| sampleCount | int | 否 | 已登记样本数 |
| recognizable | bool | 否 | 是否达门槛 |
| createdAt | string | 否 | |
| createdBy | int64 | 否 | |
| createdByName | string | 是 | |

### Photo

| JSON | 类型 | 可空 | 说明 |
|---|---|---|---|
| id | int64 | 否 | |
| petId | int64 | 否 | |
| petName | string | 是 | 冗余字段，列表展示用 |
| url | string | 否 | 原图完整地址 |
| thumbUrl | string | 是 | 缩略图完整地址；为空时客户端回退用 `url` |
| shotDate | string | 否 | `yyyy-MM-dd` |
| description | string | 是 | ≤300 |
| mimeType | string | 否 | image/jpeg 等 |
| sizeBytes | int64 | 否 | |
| width | int | 是 | |
| height | int | 是 | |
| isSample | bool | 否 | 是否已登记为样本 |
| createdBy | int64 | 否 | |
| createdByName | string | 否 | 已移出成员返回"已移出成员" |
| createdByActive | bool | 否 | |
| createdAt | string | 否 | |

### PetSample

| JSON | 类型 | 可空 | 说明 |
|---|---|---|---|
| id | int64 | 否 | |
| petId | int64 | 否 | |
| photoId | int64 | 否 | |
| url | string | 否 | 原图地址 |
| thumbUrl | string | 是 | |
| createdAt | string | 否 | |
| createdBy | int64 | 否 | |
| createdByName | string | 否 | |

### Diary

| JSON | 类型 | 可空 | 说明 |
|---|---|---|---|
| id | int64 | 否 | |
| petId | int64 | 否 | |
| content | string | 否 | 1–2000 |
| truncated | bool | 是 | 仅列表接口可能出现 |
| createdBy | int64 | 否 | |
| createdByName | string | 否 | |
| createdByActive | bool | 否 | |
| createdAt | string | 否 | |
| updatedAt | string | 否 | |

### LoginResult

| JSON | 类型 | 说明 |
|---|---|---|
| accessToken | string | |
| refreshToken | string | |
| tokenType | string | 固定 `Bearer` |
| expiresIn | int | access 有效秒数，1800 |
| user | User | |
| family | FamilyBrief \| null | `{id, name, myRole}` |

---

## 附录 B：数据库字段 → JSON 映射

| 表 | 列 | JSON | 备注 |
|---|---|---|---|
| user | account | account | |
| user | nickname | nickname | V3 新增列，可空 |
| user | status | status | int |
| family | name | name | |
| family | invite_code_hash | — | **不返回** |
| family | invite_expires_at | inviteExpiresAt | |
| family | invite_remaining_uses | inviteRemainingUses | |
| family_member | role | role | 大写字符串 |
| family_member | is_deleted | — | 仅影响 `createdByActive` / 成员列表过滤 |
| pet | avatar_path | avatarUrl | 服务端拼完整 URL |
| pet | birth_date | birthDate | DATE → `yyyy-MM-dd` |
| photo | storage_path | url | 服务端拼完整 URL |
| photo | thumb_path | thumbUrl | |
| photo | shot_date | shotDate | |
| photo | client_request_id | clientRequestId | 仅请求体，响应可不返回 |
| photo | is_deleted | — | `@TableLogic` 自动过滤 |
| 任意 | created_at | createdAt | `yyyy-MM-dd HH:mm:ss` |
| 任意 | created_by | createdBy | |

---

## 附录 C：三份文档一致性比对与裁定

**结论：三份文档无法直接保证一致，共发现 11 处需要裁定——6 处真实冲突、4 处接口缺口、1 处越权返回码口径差异。以下裁定已写入正文。**

| # | 问题 | 三份文档的实际说法 | 裁定 |
|---|---|---|---|
| **C-1** | 成员列表接口缺失 | 技术选型 §9 的 URL 清单与 §7 权限矩阵都**没有**查询成员列表的接口，但 FIG.04/06 必须有 | 并入 `GET /families/current` 的 `members[]`，不新增接口（§3.1） |
| **C-2** | 邀请码字段冲突 | 技术选型 §11 的 V2 SQL 用 `invite_used_count`（已用次数）；设计说明 §6.3 用 `invite_code_hash` + `invite_expires_at` + `invite_remaining_uses` | 以设计说明为准（更安全、支持过期）。**技术选型 V2 迁移脚本需改写**，`invite_used_count` 作废（§3.4） |
| **C-3** | 宠物标识 `petCode` | 技术选型 §7 写"PATCH /pets/{id} 的 DTO 无 petCode"，暗示存在该字段；设计说明与 SRS 的 pet 表**没有** pet_code 列 | 不设 petCode，宠物标识即 `id`。"不可修改标识"的规则保留（§4.4） |
| **C-4** | 识别配置下发通道缺失 | 技术选型 §13、设计说明 10.3 都说阈值由服务端下发，但接口清单里没有对应接口 | 新增 `GET /config/recognize`（§8） |
| **C-5** | 宠物头像上传缺失 | pet 表有 `avatar_path`，SRS 说"头像选填"，但没有任何上传入口 | **已确认：V1 不做头像**。建表保留 `avatar_path`（NULL），接口不开放，`avatarUrl` 恒为 null（§4.5） |
| **C-6** | 用户昵称缺失 | 设计说明 user 表只有 `account`，但 FIG.06 成员列表、照片"创建者"都要展示人名 | **已确认：加列** `user.nickname VARCHAR(32) NULL`（Flyway `V3__user_nickname.sql`）。注册接口增加可选 `nickname`；服务端 `displayName` / `createdByName` 取 nickname，为空回退 account 脱敏。**V1 不新增修改昵称接口** |
| **C-7** | 媒体访问控制矛盾 | 技术选型 §6 把 `/media/**` 设为 permitAll；设计说明 9.6 明确说生产不能这样，要改鉴权下载或签名 URL | 开发期保留 permitAll；生产改签名 URL。**接口结构不变，只改 url 值**（§1.9）。设计说明 9.6 的提醒是对的，但不必现在改接口 |
| **C-8** | 改归属时的样本关联 | SRS §5 说"如照片已登记为参考样本，先移除其原样本关联"；技术选型未定义接口行为，设计说明也未定 | 服务端**拒绝**并返回 `409 50003`，由客户端引导用户先解除（§6.4） |
| **C-9** | 家庭解散后的数据保留期 | SRS 写"保留 30 天（保留期待确认）"；设计说明 T-08 明确未确认 | 契约层面**不做任何清理接口**。若最终定为 30 天，由后端定时任务处理，**不新增接口**（§3.8） |
| **C-10** | 客户端刷新逻辑笔误 | 技术选型 §11 末句"刷新返回 20001（已有家庭）以外的「无家庭」状态即跳转" | 20001 是"已有家庭"，refresh 不会返回。正确逻辑见 §2.5 勘误 |
| **C-11** | 越权返回码口径不一 | SRS §2"被移除或已退出的账号再次访问本家庭数据返回 **403**"；SDD 9.3"返回 403 **或按接口约定返回资源不存在**，避免泄露信息" | **采 SDD**：资源不存在一律 404（30001/50001/50004），角色不足 40300，跨家庭不返回"存在"。**V1.3 更新**：家庭级变化不再递增 `token_version`，被移除/已退出成员不再走 401，而是按 §2.5 返回 `20008` 并跳 `/family/setup`；解散返回 `20007`。AT-08 的"成员状态即时生效"由此成立 |

### 附：顺带发现的实现级问题（非接口，但会直接卡住联调）

| # | 问题 | 位置 | 建议 |
|---|---|---|---|
| I-1 | `spring.datasource.url` 写死 `useSSL=true`，本地 MySQL 未开 SSL 会启动失败 | 技术选型 §5 | dev 用 `useSSL=false&allowPublicKeyRetrieval=true`，prod 单独配 |
| I-2 | 技术选型 §13 要求输出"128 维 embedding"，但 MobileNetV3-Small 去分类头是 **576 维** | 技术选型 §13 / 设计说明 7.2 | 必须加 128 维投影层并离线训练，或改 576 维 + PCA。**这是全项目最大的技术空洞**，识别支线开工前先定 |
| I-3 | `app.recognize.threshold` 同时存在于服务端配置与客户端判定 | 技术选型 §5 / §13 | 以 `/config/recognize` 下发值为准，客户端本地常量只做兜底 |
| I-4 | 照片逻辑删除后，样本引用会悬空 | 设计说明 6.5 | 删除照片前必须校验 `pet_sample`，无关联才允许删（已在 §6.5 约定 50003） |

---

## 12. 变更记录

| 版本 | 日期 | 变更 | 作者 |
|---|---|---|---|
| V1.0 | 2026-12-01 | 首版。基于 SRS V1.3 / TSD V1.0 / SDD V1.4 定稿字段与响应结构；补充缺失接口；裁定 10 处冲突 | — |
| V1.1 | 2026-12-01 | 项目方确认：C-6 新增 `user.nickname`（注册可选传，V1 不可改），C-5 头像 V1 不实现（`avatarUrl` 恒 null，移除该接口）；C-1/C-4 缺口接口保留 | — |
| V1.2 | 2026-12-01 | 新增 C-11：越权返回码采 SDD 的 404 口径，并记录"被移除成员实际走 401"对 AT-08 验收的影响 | — |
| V1.3 | 2026-12-02 | 令牌失效范围收窄：仅账号级变化递增 `token_version`；家庭级变化（转让/移除/退出/解散）不再吊销令牌，改由鉴权过滤器按数据库成员关系返回 `20008` / `20007`（C-11 更新，§2.5/§3.5–§3.8/§9）。样本删除改为幂等 204（§5.3）。新增 `20008` 的 403/404 双状态说明 | — |
| V1.3.1 | 2026-12-02 | 勘误：`20008` 的 HTTP 状态统一为“404/403 均可”，与 Mock 实现及客户端按 `code` 判断的现状一致（§2.5/§9）；不改字段与 URL | — |

**变更规则**：新增字段 → 次版本号 +1；修改字段类型/删除字段/改 URL → 主版本号 +1，且必须同步通知后端。
